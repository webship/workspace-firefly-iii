#!/usr/bin/env bash

# Firefly III for the Webship Workspace: build a personal finance site from the release source through Composer, with
# its settings, its database and the default accounts of the step pack (each with made-up starting money), run its own
# console, and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install firefly-iii` in core/scripts/plugins/firefly-iii/functions/, where bootstrap sources
# it after the core's own functions. Everything runs in containers (DDEV by default: `ddev composer`, `ddev exec php
# artisan …`), never on the host. Only the open-source release: no paid service, no sign-in to any service, no bank.
#
# DDEV has no project type for this system, so a site of this plugin is a project of type php that the plugin claims
# with a file of its own (.ddev/config.firefly-iii.yaml, written by the builder: the release and whether it is set up),
# and four names are the ones the core's tools look for. The plugin's name has a dash: each function is named with an
# underscore, and has the dashed name too, for a core that looks it up as the plugin is named (webship/workspace#1154):
#   set_firefly_iii_users          the default accounts                     (cmd-tools-add-users.sh <project> firefly-iii)
#   add_firefly_iii_users          make them in the site                    (the same tool, and --add-users of the builder)
#   cancel_firefly_iii_users       remove them again (the owner stays)      (cmd-tools-cancel-users.sh <project> firefly-iii)
#   testing_configure_firefly_iii  the step pack in the testing stack       (cmd-tools-testing.sh <project>)

# The step pack a site is tested with, and the release line it is required at. The test data tool the builder uses
# ships in that package (its site/ folder): the builder takes it from the release line below, or from the package
# tarball or folder FIREFLY_III_STEPS_SOURCE names.
readonly FIREFLY_III_STEPS_PACKAGE='@webship-js/firefly-iii-steps';
readonly FIREFLY_III_STEPS_VERSION='^2.0.0';

# The release the builder installs when none is asked for, and the PHP it needs.
readonly FIREFLY_III_DEFAULT_VERSION='6.7.22';
readonly FIREFLY_III_PHP='8.5';

# The default accounts, the ones a scenario logs in as: administrator (the owner of the site, its first account: the
# system settings) and member (an account without the owner's role). The site signs in by email address. Accounts are
# configuration: a test suite never creates or deletes one.
function set_firefly_iii_users() {
  users=(administrator member);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd.123123' ;
  done
  user_administrator_role='owner';
  user_member_role='';
}
function set_firefly-iii_users() { set_firefly_iii_users "$@" ; }

# Is this folder a site of this plugin? The builder leaves .ddev/config.firefly-iii.yaml in it.
function firefly_iii_is_project() {
  [ -f "$1/.ddev/config.firefly-iii.yaml" ] ;
}

# Go to the project a tool was asked about, or say why not.
function firefly_iii_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! firefly_iii_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a personal finance site of this plugin (it has no .ddev/config.firefly-iii.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# Was the site set up (built with --install)?
function firefly_iii_is_installed() {
  grep -q '^  - FIREFLY_III_SET_UP=true$' "${1:-.}/.ddev/config.firefly-iii.yaml" 2>/dev/null ;
}

# The plugin's claim on the project, and what the web container is told: the release and whether it is set up. Also a
# memory cap for the web and database containers.
function firefly_iii_write_ddev_config() {
  local project_path="$1" version="$2" install="$3" ;
  cat > "${project_path}/.ddev/config.firefly-iii.yaml" <<YAMLEOF
# The claim of the workspace's Firefly III plugin on this project (a personal finance site from the release source).
# Written by the builder of the workspace; build again rather than editing by hand.
web_environment:
  - FIREFLY_III_VERSION=${version}
  - FIREFLY_III_SET_UP=${install}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.firefly-iii-memory.yaml" <<YAMLEOF
# The memory cap of the containers of this personal finance site (written by the builder of the workspace).
services:
  web:
    mem_limit: 1g
  db:
    mem_limit: 1g
YAMLEOF
}

# The test data tool of the step pack (site/tools/webship-test-setup.php), into the root of the application: from the
# tarball or folder FIREFLY_III_STEPS_SOURCE names, else from npm at the release line of this plugin (npm runs in the
# web container).
function firefly_iii_fetch_test_tool() {
  local project_path="$1" ;
  local target="${project_path}/webship-test-setup.php" ;
  if [ -n "${FIREFLY_III_STEPS_SOURCE:-}" ] && [ -d "${FIREFLY_III_STEPS_SOURCE}/site" ] ; then
    cp "${FIREFLY_III_STEPS_SOURCE}/site/tools/webship-test-setup.php" "${target}" || return 1 ;
  elif [ -n "${FIREFLY_III_STEPS_SOURCE:-}" ] && [ -f "${FIREFLY_III_STEPS_SOURCE}" ] ; then
    tar -xzf "${FIREFLY_III_STEPS_SOURCE}" -O package/site/tools/webship-test-setup.php > "${target}" || return 1 ;
  else
    ddev exec "cd /tmp && rm -rf webship-js-firefly-iii-steps-*.tgz && npm pack --silent '${FIREFLY_III_STEPS_PACKAGE}@${FIREFLY_III_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-firefly-iii-steps-*.tgz -O package/site/tools/webship-test-setup.php > /var/www/html/webship-test-setup.php && rm -f webship-js-firefly-iii-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -s "${target}" ] || { echo "The test data tool of ${FIREFLY_III_STEPS_PACKAGE} was not found." ; return 1 ; } ;
}

# Run the test data tool (users, cancel, counts, tidy) in the web container. The password of the accounts goes in a
# file only its owner reads, which the tool reads and this function deletes: never on a command line. The site's own
# log lines are left out of what it prints.
function firefly_iii_test_tool() {
  local action="$1" password="${2:-}" ;
  [ -f webship-test-setup.php ] || { echo "The test data tool is not in the site: build it again with --install." ; return 1 ; } ;
  local accounts="" ;
  if [ "${#users[@]}" -gt 0 ] ; then
    local user role ;
    for user in "${users[@]}" ; do
      role="user_${user}_role" ;
      accounts="${accounts:+${accounts},}${user}:${!role}" ;
    done
  fi
  if [ -n "${password}" ] ; then
    ( umask 077 ; printf '%s\n' "${password}" > .webship-test-password ) || return 1 ;
  fi
  ddev exec "WEBSHIP_TEST_ACCOUNTS='${accounts}' WEBSHIP_TEST_PASSWORD_FILE=.webship-test-password php webship-test-setup.php ${action} > /tmp/webship-test-tool.log 2>&1; s=\$?; grep -v -e '^\[20[0-9][0-9]-' /tmp/webship-test-tool.log || true; exit \$s" < /dev/null ;
  local status=$? ;
  rm -f .webship-test-password ;
  return ${status} ;
}

# The release source through Composer (without its development packages), and the built pages of the newer layout
# (public/build), which ship only in the release archive: taken from the archive of the same release, checked against
# its published checksum.
function firefly_iii_download() {
  local version="$1" ;
  ddev composer create-project "grumpydictator/firefly-iii:${version}" --no-dev --prefer-dist --no-interaction < /dev/null || return 1 ;
  ddev exec "cd /tmp && curl -fsSL --retry 3 -o release.tgz https://github.com/firefly-iii/firefly-iii/releases/download/v${version}/FireflyIII-v${version}.tar.gz \
    && curl -fsSL --retry 3 https://github.com/firefly-iii/firefly-iii/releases/download/v${version}/FireflyIII-v${version}.tar.gz.sha256 | awk '{print \$1\"  release.tgz\"}' | sha256sum -c --quiet - \
    && tar xzf release.tgz -C /var/www/html ./public/build && rm release.tgz" < /dev/null ;
}

# A setting of .env, set or added.
function firefly_iii_set_env() {
  ddev exec "if grep -q '^$1=' .env; then sed -i 's#^$1=.*#$1=$2#' .env; else echo '$1=$2' >> .env; fi" < /dev/null ;
}

# The settings (production, the site's address, the project's database, UTC, mail to the project's mail catcher, no
# outside exchange rates), the application key, then the database: migrations and seeds, the release's own upgrade and
# correction steps, and the keys of its API.
function firefly_iii_install() {
  local base_url="$1" ;
  local pair ;
  for pair in "APP_ENV=production" "APP_DEBUG=false" "APP_URL=${base_url}" "SITE_OWNER=administrator@example.com" \
    "TRUSTED_PROXIES=**" "TZ=UTC" "DB_HOST=db" "DB_DATABASE=db" "DB_USERNAME=db" "DB_PASSWORD=db" "MAIL_MAILER=smtp" \
    "MAIL_HOST=localhost" "MAIL_PORT=1025" "MAIL_FROM=noreply@example.com" "ENABLE_EXTERNAL_RATES=false" \
    "ENABLE_EXCHANGE_RATES=false" "APP_LOG_LEVEL=notice" ; do
    firefly_iii_set_env "${pair%%=*}" "${pair#*=}" || return 1 ;
  done
  ddev exec "php artisan key:generate --force --no-interaction" < /dev/null > /dev/null || return 1 ;
  ddev exec "php artisan migrate --seed --force --no-interaction && php artisan firefly-iii:upgrade-database && php artisan firefly-iii:correct-database && php artisan firefly-iii:report-integrity && php artisan firefly-iii:laravel-passport-keys" < /dev/null > /dev/null ;
}

# The release the site runs.
function firefly_iii_versions() {
  local version ;
  version="$(sed -n 's/^  - FIREFLY_III_VERSION=//p' .ddev/config.firefly-iii.yaml)" ;
  echo "Firefly III ${version:-(unknown)}" ;
}

# Build a site from nothing: the project and the release; with --install its settings and database, with --add-users
# the default accounts and their starting money.
function firefly_iii_build() {
  trim_project_name ;
  local base_url="https://${PROJECT_NAME}.ddev.site" ;
  local version="${FIREFLY_VERSION:-${FIREFLY_III_DEFAULT_VERSION}}" ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;
  local install='false' ;

  if ! [[ "${version}" =~ ^6\.[0-9]+\.[0-9]+$ ]] ; then
    echo "--firefly-version takes a release such as ${FIREFLY_III_DEFAULT_VERSION} (the default), not ${version}. Nothing was changed." ;
    exit 1 ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--add-users needs --install: the accounts live in the site's database." ;
    exit 1 ;
  fi
  if [ ${#PROJECT_NAME} -gt 40 ] || ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]] ; then
    echo "The project name ${PROJECT_NAME} must be small letters, digits and dashes (its address and its containers take it). Nothing was changed." ;
    exit 1 ;
  fi
  [ "${INSTALL}" == 'yes' ] && install='true' ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  # A project of the same name goes first, with its containers and volumes.
  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  ddev config --project-type=php --docroot=public --project-name=${PROJECT_NAME} --php-version=${FIREFLY_III_PHP} \
    --webserver-type=nginx-fpm --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  firefly_iii_write_ddev_config "${project_path}" "${version}" "${install}" || exit 1 ;
  ddev_up start -y < /dev/null || exit 1 ;

  echo "The release source ${version} through Composer." ;
  firefly_iii_download "${version}" || { echo "The release ${version} could not be downloaded." ; exit 1 ; } ;

  if [ "${INSTALL}" == 'yes' ] ; then
    echo "The settings, the database and the release's own upgrade and correction steps." ;
    firefly_iii_install "${base_url}" || { echo "The set-up failed." ; exit 1 ; } ;
    firefly_iii_fetch_test_tool "${project_path}" || { echo "The test data tool could not be fetched from ${FIREFLY_III_STEPS_PACKAGE}." ; exit 1 ; } ;
    if [ "${ADD_USERS}" == 'yes' ] ; then
      set_firefly_iii_users ;
      echo "The default accounts and their starting money." ;
      firefly_iii_test_tool users "${user_administrator_password}" || { echo "The accounts could not be made." ; exit 1 ; } ;
    fi
  fi

  echo "${doc_name} ${PROJECT_NAME} has been built: $(firefly_iii_versions), at ${base_url}." ;
  if [ "${INSTALL}" == 'yes' ] && [ "${ADD_USERS}" == 'yes' ] ; then
    echo "The default accounts: administrator (the owner) and member (each @example.com, the workspace's shared password), each with an everyday account, a savings account and a cash wallet." ;
  elif [ "${INSTALL}" == 'yes' ] ; then
    echo "No account yet: the first visitor of ${base_url}/register signs up as the owner. Add the default accounts with cmd-tools-firefly-iii-artisan.sh ${PROJECT_NAME} --add-users." ;
  else
    echo "The release source as it comes (built without --install): no settings, no database." ;
  fi
  users=() ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch "${base_url}" ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# Make the default accounts in the site (an account that is there gets its password back and is unblocked), each with
# the starting money when it has none.
function add_firefly_iii_users() {
  firefly_iii_enter_project || return 1 ;
  if ! firefly_iii_is_installed ; then
    echo "${PROJECT_NAME} is not set up (it was built without --install): build it again with --install." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name user_mail user_role ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name"; user_mail="user_${user}_mail"; user_role="user_${user}_role";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo "      User mail: ${!user_mail}";
    echo "  User password: the workspace's shared password";
    echo "      User role: ${!user_role:-(none)}";
    echo " ================================================================= ";
  done
  local status=0 password="user_${users[0]}_password" ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || status=1 ;
  fi
  firefly_iii_test_tool users "${!password}" || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}
function add_firefly-iii_users() { add_firefly_iii_users "$@" ; }

# Remove the default accounts but the first one (the owner stays: the site is theirs), with their money.
function cancel_firefly_iii_users() {
  firefly_iii_enter_project || return 1 ;
  if ! firefly_iii_is_installed ; then
    echo "${PROJECT_NAME} is not set up (it was built without --install)." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo " ================================================================= ";
  done
  local status=0 ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || status=1 ;
  fi
  firefly_iii_test_tool cancel || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}
# cmd-tools-cancel-users.sh looks for the cancel by the plugin's name with its dashes (webship/workspace#1154).
function cancel_firefly-iii_users() { cancel_firefly_iii_users "$@" ; }

# What cmd-tools-firefly-iii-artisan.sh does: the first of --artisan, --cron, --logs, --counts, --tidy, --add-users,
# --cancel-users that was asked for; with none of them, what the site is.
function firefly_iii_artisan_tool() {
  trim_project_name ;
  firefly_iii_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${ARTISAN}" == '_none_' ] ; then
    local command="${ARTISAN%% *}" ;
    if ! [[ "${command}" =~ ^[a-z][a-z0-9:_-]*$ ]] ; then
      echo "--artisan takes a command of the application's console (firefly-iii:output-version, firefly-iii:cron …), not ${command}." ;
      exit 1 ;
    fi
    ddev exec "php artisan ${ARTISAN}" < /dev/null ;
    exit $? ;
  fi

  if [ "${CRON}" == 'yes' ] ; then
    ddev exec "php artisan firefly-iii:cron" < /dev/null ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev exec "tail -n 200 \$(ls -t storage/logs/*.log | head -n 1)" < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] || [ "${TIDY}" == 'yes' ] ; then
    if firefly_iii_is_installed ; then
      firefly_iii_test_tool "$([ "${TIDY}" == 'yes' ] && echo tidy || echo counts)" ;
    else
      echo "${PROJECT_NAME} is not set up (it was built without --install)." ;
    fi
  elif [ "${ADD_USERS}" == 'yes' ] ; then
    set_firefly_iii_users ;
    add_firefly_iii_users ;
  elif [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_firefly_iii_users ;
    cancel_firefly_iii_users ;
  else
    echo "${doc_name}/${PROJECT_NAME}: $(firefly_iii_versions)" ;
    echo "  the site:            https://${PROJECT_NAME}.ddev.site" ;
    if firefly_iii_is_installed ; then
      echo "  the accounts:        administrator (the owner) and member, each @example.com, the workspace's shared password (when made with --add-users)" ;
    else
      echo "  the release source as it comes (built without --install): no settings, no database" ;
    fi
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a site of this plugin. The core's testing_configure calls this in the project
# folder once webship-js is scaffolded and before the dependencies are installed; for a project that is not one of this
# plugin's it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives cucumber.js
# the tags that keep the pack's assertions that must fail and its first-run sign-up out of a normal run, the browser
# messages every page of the site causes, and the users registry of the default accounts (a handle a scenario reads,
# mapped to an account), and writes a first feature when the project has none of its own. Every part is skipped when it
# is already there, so a second run adds what the first missed and never resets a suite.
function testing_configure_firefly_iii() {
  local project_path="$1";
  firefly_iii_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Firefly III: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the personal finance step pack (${FIREFLY_III_STEPS_PACKAGE} ${FIREFLY_III_STEPS_VERSION}).";
  set_firefly_iii_users ;
  local registry="" user user_mail user_password ;
  for user in "${users[@]}" ; do
    user_mail="user_${user}_mail"; user_password="user_${user}_password";
    registry="${registry}${user}|${!user_mail}|${!user_password}"$'\n' ;
  done

  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${FIREFLY_III_STEPS_PACKAGE}" "${FIREFLY_III_STEPS_VERSION}" 'CMS' "${registry}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry, address = sys.argv[1:7]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail and its first-run sign-up (a site with no account) are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail and not @first-run',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail and the first-run sign-up out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*javascript:", src, re.M):
    additions += [
        pad + "// Left out: every page of this release makes the browser log an invalid source of its Content Security Policy",
        pad + "// ('https://') and a missing translation file of its newer layout (status of 404); neither is a step's fault.",
        pad + "javascript: { mode: process.env.WEBSHIP_JS_ERROR_MODE || 'warn', levels: ['error'], ignore: \"invalid source: 'https://'|status of 404\", beforeScenario: false, afterScenario: true },",
    ]
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The users registry: a handle a scenario reads, mapped to an account of the site (the default accounts:",
        pad + "// cmd-tools-firefly-iii-artisan.sh --add-users). Override one with %s_<HANDLE>_EMAIL and _PASSWORD." % prefix,
        pad + "users: {",
    ]
    for handle, mail, password in rows:
        env = '%s_%s' % (prefix, handle.upper())
        additions.append(pad + "  %s: { email: process.env.%s_EMAIL || '%s', password: process.env.%s_PASSWORD || '%s' }," % (handle, env, mail, env, password))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the site (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the site yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/firefly-iii/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the sign-in, the accounts and their money" ;
  fi

  # The scenarios log in as the default accounts: make sure a site that is set up has them.
  if firefly_iii_is_installed "${project_path}" ; then
    if ( cd "${project_path}" && firefly_iii_test_tool users "${user_administrator_password}" > /dev/null 2>&1 ) ; then
      echo "  the default accounts are in the site (${users[*]})" ;
    else
      echo "  The default accounts could not be made: is the site running (ddev start in ${project_path})?" ;
    fi
  else
    echo "  ${PROJECT_NAME:-the site} is not set up (built without --install): tests/features/site.feature needs its accounts." ;
  fi
}
function testing_configure_firefly-iii() { testing_configure_firefly_iii "$@" ; }
