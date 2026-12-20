<p align="center"><img src="https://raw.githubusercontent.com/webship/firefly-iii-steps/2.0.x/assets/logo.svg" alt="Firefly III logo" width="120"></p>

# @webship.co/workspace-firefly-iii

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-firefly-iii) · [GitHub](https://github.com/webship/workspace-firefly-iii) · [Issues](https://github.com/webship/workspace-firefly-iii/issues) · [Releases](https://github.com/webship/workspace-firefly-iii/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Firefly III for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a real
personal finance site, in containers (the release source through Composer, set up with its own database steps), a
tool that runs the application's own console and daily job, the default accounts with their made-up starting money, the
[personal finance step pack](https://github.com/webship/firefly-iii-steps) wired into the workspace's testing setup,
and its AI items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a personal finance site is a row like any other, so the row menus
the core draws (start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its sites with a file
of its own (`.ddev/config.firefly-iii.yaml`), so the Tests menu of the row offers the plugin's test users (see
[The default accounts](#the-default-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its site the way the
workspace's other PHP plugins do: a project of type php with the application's code in the web container.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-firefly-iii --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate firefly-iii --with-needs                        # plugins.firefly-iii in settings.yml
bash core/scripts/plugins.sh --install firefly-iii                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure firefly-iii                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require firefly-iii --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove firefly-iii` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-firefly-iii-project.sh`, `cmd-tools-firefly-iii-artisan.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `firefly-iii-site-builder`, `firefly-iii-tester` | `ai-agents/` |
| The skill `firefly-iii-scenarios` | `ai-skills/` |
| The command `/firefly-iii-test` | `ai-commands/` |
| The prompts `firefly-iii-build-and-test`, `firefly-iii-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate firefly-iii --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install firefly-iii
```

Everything the builder runs for a site runs in containers, through the container tool the workspace already needs:
Composer, curl (which fetches the built pages of the release archive), PHP, npm (which fetches the test data tool from
the step pack's package) and the database are the containers'. The plugin asks for no command of its own on the
machine. Its sites run on DDEV, the workspace's default runtime; the builder does not offer the other runtimes of the
workspace yet.

A site is light: a web and a database container, each capped at 1 GB, about 700 MB of memory in use, on the images
the workspace's PHP projects share; the installed site is about 300 MB.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-firefly-iii-project.sh` | The builder, in the Build list as **Firefly III (personal finance, with the test accounts)**, installed into every sites folder |
| `commands/cmd-tools-firefly-iii-artisan.sh` | The application's own console and the run of a site: what the site is, a console command, its daily job, its log, what it holds, a tidy-up, the default accounts |
| `scripts/functions/fun-firefly-iii.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_firefly_iii_users`, `add_firefly_iii_users`, `cancel_firefly_iii_users`, `testing_configure_firefly_iii`, each also under its dashed name, `set_firefly-iii_users` and so on, for webship/workspace#1154) |
| `scripts/args/arg-firefly-iii.sh`, `arg-firefly-iii-artisan.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature a site gets when testing is set up |
| `ai/agents/firefly-iii-site-builder.md` | The agent that builds and maintains sites with these commands |
| `ai/agents/firefly-iii-tester.md` | The agent that writes and runs scenarios with the personal finance step pack |
| `ai/skills/firefly-iii-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real site, three example features |
| `ai/commands/firefly-iii-test.md` | The slash command `/firefly-iii-test <site>`: set up, match every step, run, report |
| `ai/prompts/firefly-iii-build-and-test.md`, `firefly-iii-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Firefly III here |
| `features/firefly-iii.feature` | Scenarios for the dashboard's own browser suite |

The test data tool itself (`site/tools/webship-test-setup.php` of `@webship-js/firefly-iii-steps`) is not copied here:
the builder takes it from the step pack's package at the release line it pins (`^2.0.0`), so the site the workspace
builds is the one the pack's CI proves. `FIREFLY_III_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes
it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from the reference

DDEV has no project type for this system. The plugin keeps the shape of the reference and changes only this:

| | WordPress (the reference) | Firefly III |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=php --docroot=public`, PHP 8.5, MariaDB, nginx |
| Recognised by | The DDEV project type | The file `.ddev/config.firefly-iii.yaml`: the release, whether it is set up, and the plugin's claim on the project |
| Getting the code | `wp core download` | `ddev composer create-project grumpydictator/firefly-iii:<release> --no-dev`, and the built pages of the newer layout (`public/build`) from the release archive of the same release, its checksum checked |
| Install | `wp core install` | `--install`: `.env` (production, the address, the database, UTC, mail to the mail catcher, no outside exchange rates), the application key, `migrate --seed` and the release's own upgrade and correction steps |
| Accounts | WP-CLI | The step pack's test data tool (`php webship-test-setup.php users`) in the web container, the password in a file only its owner reads (never on a command line) |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core offers the plugin's test users (`firefly-iii`) |

No public domain, no bank and no account anywhere: the site answers at `https://<name>.ddev.site` through the container
tool's router. Firefly III is under the AGPL-3.0 licence.

## Users and roles

The accounts the plugin makes, the ones a scenario logs in as.

| User | Role | What they can do |
| --- | --- | --- |
| `administrator` | owner (the first account) | Their own money, and the system settings |
| `member` | none | Their own money |

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build a site

```bash
cd ~/workspace/dev
bash cmd-firefly-iii-project.sh fireflysite --install --add-users                              # the current release, 6.7.22
bash cmd-firefly-iii-project.sh fireflysite --firefly-version 6.7.22 --install --add-users     # a release
bash cmd-firefly-iii-project.sh fireflysite --install                                          # no account: the first visitor signs up as the owner
bash cmd-firefly-iii-project.sh fireflybare                                                    # the release source as it comes
```

| Flag | What it does |
| --- | --- |
| `--install` | The settings, the database and the release's own upgrade and correction steps. Without `--add-users` the site has no account and its first visitor signs up as its owner |
| `--add-users` | With `--install`: the accounts administrator (the owner) and member, each with the made-up starting money of the step pack |
| `--firefly-version <6.X.Y>` | The release, `6.7.22` (the current one) by default |
| `--launch` | Open the site when it is ready |

The site answers at `https://fireflysite.ddev.site`. A project of the same name is deleted first, with its database.
A build takes about five minutes (Composer, then the database steps).

### Work on a site

```bash
bash cmd-tools-firefly-iii-artisan.sh fireflysite                                       # release, address, accounts
bash cmd-tools-firefly-iii-artisan.sh fireflysite --artisan "firefly-iii:output-version"   # a command of the console
bash cmd-tools-firefly-iii-artisan.sh fireflysite --cron                                # the daily job (recurring transactions that are due)
bash cmd-tools-firefly-iii-artisan.sh fireflysite --logs                                # the end of the site's own log
bash cmd-tools-firefly-iii-artisan.sh fireflysite --counts                              # what the site holds
bash cmd-tools-firefly-iii-artisan.sh fireflysite --tidy                                # remove what a stopped test run left
bash cmd-tools-firefly-iii-artisan.sh fireflysite --add-users                           # the default accounts again
bash cmd-tools-firefly-iii-artisan.sh fireflysite --cancel-users                        # remove them (the owner stays)
```

### The default accounts

| Account | Address | Role | Handle in the tests |
| --- | --- | --- | --- |
| `administrator` | `administrator@example.com` | owner | `administrator` |
| `member` | `member@example.com` | none | `member` |

Each account signs in by its email address with the password of the workspace's other default lists, and starts with
an everyday account (€1,500.00), a savings account (€500.00) and a cash wallet; every amount is made up. The site's own
forms take passwords of 16 characters or more; the build sets these, so the shorter shared password signs in all the
same. They are written by the step pack's test data tool, run in the web container; the password goes in a file only
its owner reads, which is deleted right after (never on a command line). **Cancel** removes every account but the
owner's, with its money. They are for local sites and for tests.

The row's Tests menu offers **Add the test users** and **Cancel the test users** for a site this plugin claims: they
run the same list as

```bash
bash cmd-tools-add-users.sh fireflysite firefly-iii       # the core's tool, with the plugin's list
bash cmd-tools-cancel-users.sh fireflysite firefly-iii
```

A site built without `--install` is not set up: the tools say so and change nothing.

### Test a site

```bash
bash cmd-tools-testing.sh fireflysite                  # webship-js, the step pack, the users registry, a first feature
bash cmd-tools-testing.sh fireflysite --run            # run the suite in the container
bash cmd-tools-testing.sh fireflysite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a personal finance site it also adds `@webship-js/firefly-iii-steps`
to `package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the two browser messages
every page of the site causes (an invalid source of its Content Security Policy, a missing translation file), the users
registry (the handles above, overridable with `CMS_<HANDLE>_EMAIL` and `_PASSWORD`), the tags that keep the pack's
assertions that must fail and its first-run sign-up out of a normal run, and the site's address in place of the
starter's `http://localhost:8080`. It places `tests/features/site.feature` when the project has none, and makes sure the
default accounts are in a site that is set up. Run it again and it adds what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `firefly-iii-scenarios` lists them
by area):

```gherkin
Feature: Planning
  Scenario: A budget for food
    Given I am a logged in user with the "member" user
    When I create the budget "Webship test Food"
    And I plan "200" for the budget "Webship test Food" this period
    Then the budget "Webship test Food" should have "€200.00" planned this period
    When I delete the budget "Webship test Food" for good
```

`tests/features/site.feature` and the features of the step pack pass on a site built with `--install --add-users`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `firefly-iii-site-builder` | Build, maintain or remove a site with the commands above, in containers only |
| Agent | `firefly-iii-tester` | Set the testing stack up, look at the pages in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never creates an account in a suite and never writes a platform name into a step phrase |
| Skill | `firefly-iii-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the handles of the users registry, the traps found on a real site, and three features that pass on a site with the default accounts |
| Command | `/firefly-iii-test <site> [feature or @tag]` | Run the suite of a site from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `firefly-iii-build-and-test` | Start a session that builds a site, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `firefly-iii-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of a site |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh firefly-iii-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh firefly-iii-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh firefly-iii-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/firefly-iii.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
