Build a personal finance site of Firefly III with its default accounts in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the personal finance site named <name> from the release <6.7.22|6.X.Y> with its default accounts in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is a site somebody still needs
# a project of type php (PHP 8.5, nginx, MariaDB, each container capped at 1 GB, about 700 MB in use, the release about 300 MB): check free -g and df -h / first, build one site at a time
# nothing on the host: PHP, Composer and the database run in their containers; only the open-source release, no bank, no account anywhere; every amount is made up
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-firefly-iii-project.sh <name> --firefly-version <6.7.22|6.X.Y> --install --add-users
   (the release through Composer, its database, the accounts administrator and member with their starting money)
2. bash cmd-tools-firefly-iii-artisan.sh <name>
   tell me the release, the address and the accounts it lists
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, the users registry and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the release, how many scenarios and steps passed.
Then ask me whether to keep the site or remove it with: bash cmd-tools-remove.sh <name>
"""
```
