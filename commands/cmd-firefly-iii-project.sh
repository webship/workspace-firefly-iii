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
