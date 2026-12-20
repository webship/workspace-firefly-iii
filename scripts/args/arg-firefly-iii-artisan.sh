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
