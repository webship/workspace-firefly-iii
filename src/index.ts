/**
 * Firefly III for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the console tool in the
 * sites folders, their functions and argparse under core/scripts/plugins/firefly-iii/ (with the first feature of a
 * site), and its AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI
 * Skills, the command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder
 * is in the Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any
 * other. What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A personal finance site is a DDEV project of type php: the plugin claims it with
 * .ddev/config.firefly-iii.yaml, and the core's tools call its functions under firefly-iii (firefly_iii in a bash
 * function name, with the dashed name too).
 */
export const PLATFORM = 'firefly-iii';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-firefly-iii-project.sh', 'cmd-tools-firefly-iii-artisan.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['firefly-iii-site-builder', 'firefly-iii-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['firefly-iii-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['firefly-iii-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['firefly-iii-build-and-test', 'firefly-iii-scenarios-for-an-area'];

/** What the assistant is told about Firefly III in this workspace. */
export function assistantContext(): string {
  return [
    'Firefly III (a plugin, @webship.co/workspace-firefly-iii): a personal finance site is built with',
    '`bash cmd-firefly-iii-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos):',
    'the release source (6.7.22 by default, with `--firefly-version`) through Composer in the web container,',
    'in a DDEV project of type php with the public docroot (PHP 8.5, nginx, MariaDB, each container capped at 1 GB) at https://<name>.ddev.site.',
    '`--install` writes its settings and runs its own database steps;',
    '`--add-users` makes the accounts administrator (the owner of the site) and member, each @example.com with the workspace\'s shared password',
    'and the made-up starting money of the step pack @webship-js/firefly-iii-steps (an everyday account, a savings account and a cash wallet).',
    '`bash cmd-tools-firefly-iii-artisan.sh <name>` says what the site is; `--artisan <command>` runs a command of its console in the web container,',
    '`--cron` runs its daily job (the recurring transactions that are due), `--logs` shows its log,',
    '`--counts` says what the site holds, `--tidy` removes what a stopped test run left, `--add-users` and `--cancel-users` manage the default accounts.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the personal finance step pack; `--run` runs the suite.',
    `For personal finance work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source release: never a paid service, a bank connection or a sign-in to any service.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
