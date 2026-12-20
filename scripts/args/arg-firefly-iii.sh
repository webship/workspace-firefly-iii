#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Set the site up: its settings, its database and its own upgrade and correction steps. Without --add-users it has no account yet, and its first visitor signs up as its owner. Without --install the release source as it comes.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, make the default accounts administrator (the owner of the site) and member, each @example.com with the workspace\'s shared password and the made-up starting money of the step pack (an everyday account, a savings account and a cash wallet). What the test scenarios log in as.')
parser.add_argument('-v', '--firefly-version',
                    default="",
                    help='The release, 6.7.22 (the current one) by default. Example: --firefly-version 6.7.22')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the site in a browser when it is ready.')
ARGEOF
cat > scripts/args/arg-firefly-iii-artisan.sh <<'EOF'
#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The personal finance site in this workspace.')
parser.add_argument('-t', '--artisan',
                    default="_none_",
                    help='A command of the application\'s own console and its arguments, run in the web container (firefly-iii:output-version, firefly-iii:cron, firefly-iii:report-integrity ...). Example: --artisan "firefly-iii:output-version"')
parser.add_argument('-c', '--cron',
                    action='store_true',
                    default=False,
                    help='Run the site\'s daily job once (it makes the recurring transactions that are due, and more).')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the site\'s own log.')
parser.add_argument('--counts',
                    action='store_true',
                    default=False,
                    help='Say what the site holds (accounts, transactions, budgets, categories, tags, subscriptions, piggy banks, rules, recurring transactions), to compare test runs.')
parser.add_argument('--tidy',
                    action='store_true',
                    default=False,
                    help='Remove what a stopped test run left behind (everything named "Webship test ...").')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Make the default accounts administrator and member again (their passwords back, unblocked, with their starting money when they have none).')
parser.add_argument('-x', '--cancel-users',
                    action='store_true',
                    default=False,
                    help='Remove every account but the first one (the owner stays: the site is theirs).')
ARGEOF
cat > commands/cmd-firefly-iii-project.sh <<'EOF'
#!/usr/bin/env bash

# workspace-name: Firefly III (personal finance, with the test accounts)

# Installed by the Firefly III plugin (plugins.sh --install firefly-iii); __WORKSPACE__ is the workspace it was
# installed into.
#
# Build a personal finance site in containers: the release source of Firefly III through Composer, in a project of type
# php with the public docroot at https://<name>.ddev.site. With --install its settings, its database and its own upgrade
# and correction steps; with --add-users its default accounts administrator (the owner) and member, each with the
# made-up starting money of the step pack.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="firefly-iii";
distribution_title="Firefly III";
distribution_webroot="public";

ARGPARSE_DESCRIPTION="Build a Firefly III site in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/firefly-iii/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/firefly-iii/args/arg-firefly-iii.sh || exit 1 ;

shift $#;

firefly_iii_build ;
