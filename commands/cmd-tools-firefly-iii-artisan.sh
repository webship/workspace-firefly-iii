#!/usr/bin/env bash

# Installed by the Firefly III plugin (plugins.sh --install firefly-iii); __WORKSPACE__ is the workspace it was
# installed into.
#
# The application's own console and the run of one personal finance site of this workspace, in its containers: say
# what the site is, run a console command, run its daily job, show its log, say what it holds, remove what a stopped
# test run left, add or cancel the default accounts. Nothing here runs on the host.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="firefly-iii";

ARGPARSE_DESCRIPTION="Run the application's own console for a personal finance site of __WORKSPACE__: status, a command, the daily job, its log, what it holds, a tidy-up, the default accounts"
# The args file comes with the plugin: core/scripts/plugins/firefly-iii/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/firefly-iii/args/arg-firefly-iii-artisan.sh || exit 1 ;

shift $#;

firefly_iii_artisan_tool ;
