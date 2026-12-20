---
name: firefly-iii-scenarios
description: Write webship-js scenarios for a personal finance site of Firefly III in the Webship Workspace from phrases that exist — the personal finance step pack's steps by area (the sign-in form and its refusal, the owner's system settings, multi-factor authentication screens, asset, expense and revenue accounts, withdrawals, deposits, transfers and split transactions, budgets and the period's totals, categories, tags, subscriptions, piggy banks, rules, recurring transactions, reports, the export, the side menu), the handles of the users registry, the traps found on a real site, and three features that pass on a site built with the default accounts. Use when writing or fixing a scenario for a personal finance site, choosing a step for a page, or turning a manual check into a feature.
---

# firefly-iii-scenarios

Scenarios for a personal finance site built with the Firefly III plugin (`bash cmd-firefly-iii-project.sh <site>
--install --add-users`, the release with the default accounts and their made-up starting money) in a container-based
workspace (DDEV by default), tested with webship-js and `@webship-js/firefly-iii-steps` once
`bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in the pack or in webship-js; a scenario
names no platform.

## The accounts

Log in by a handle of the users registry in `cucumber.js`: `administrator` (the owner of the site: the system settings)
and `member` (its own money only). Each starts with "Everyday account" (€1,500.00), "Everyday account savings account"
(€500.00) and "Cash wallet" (€0.00).

```gherkin
Given I am a logged in user with the "member" user
When I log in as "member" with the login form
When I log in with the email "member@example.com" and the password "Not-the-password-123"
Then the login should be refused with "These credentials do not match our records."
Then I should be logged in as "member"
When I log out
Then I should see the sign-in form
Then I should be kept out of the system settings
Then I should reach the system settings
Then new sign-ups should be closed
Then multi-factor authentication should be off for my account
Then the multi-factor set-up should offer a QR code and a code field
```

## Records

The kinds: asset account, expense account, revenue account, budget, category, tag, subscription, piggy bank, rule group,
rule, recurring transaction.

```gherkin
When I create the category "Webship test Groceries"
When I create the asset account "Webship test Travel fund" with:
  | Opening balance      | 250        |
  | Opening balance date | 2026-01-01 |
When I try to create the asset account "Webship test No date" with:
  | Opening balance | 250 |
Then the form should be refused with "The opening balance date field is required"
Then the site should confirm "Stored new category"
Then the list of categories should show "Webship test Groceries"
Then the asset account "Everyday account" should hold "€1,500.00"
Then the dashboard should show the "Everyday account" box
When I delete the category "Webship test Groceries" for good
```

## Transactions

```gherkin
When I record a withdrawal "Webship test Lunch" of "12.50" from "Everyday account" to "Webship test Corner shop"
When I record a deposit "Webship test Salary" of "1000" from "Webship test Employer" to "Everyday account"
When I record a transfer "Webship test Saving up" of "100" from "Everyday account" to "Everyday account savings account"
When I record a split withdrawal "Webship test Weekly shop" from "Everyday account" with these parts:
  | description        | amount | to                  |
  | Webship test Bread | 3.20   | Webship test Bakery |
  | Webship test Milk  | 1.80   | Webship test Dairy  |
Then the transaction "Webship test Lunch" should move "€12.50" from "Everyday account" to "Webship test Corner shop"
Then the transaction "Webship test Weekly shop" should have 2 parts
Then the withdrawals of this period should list "Webship test Lunch"
When I delete the transaction "Webship test Lunch" for good
```

## Planning and looking back

```gherkin
When I plan "200" for the budget "Webship test Food" this period
Then the budget "Webship test Food" should have "€200.00" planned this period
Then the planned total of this period should be "€200.00"
When I put "50" into the piggy bank "Webship test Holiday"
Then the piggy bank "Webship test Holiday" should have "€50.00" saved
When I create the rule "Webship test Lunch rule" in the rule group "Webship test Sorting" that sets the category "Webship test Eating out" when the description contains "lunch"
Then the transaction "Webship test lunch at work" should be in the category "Webship test Eating out"
When I schedule the recurring withdrawal "Webship test Streaming plan" of "9.99" from "Everyday account" to "Webship test Streaming" every month
Then the recurring transaction "Webship test Streaming plan" should repeat "Every month on the"
When I run the "Default financial report" for "Everyday account" over this month
Then the report should have the "Account balances" panel
When I export all transactions
Then the exported file should have the column "description"
When I follow "Budgets" in the side menu
Then the page should be titled "Budgets"
```

## Traps found on a real site

- A guided tour covers a page the first time an account opens it; the steps close it, a plain click step does not.
- A transaction to a name the site does not know makes a new expense (or revenue) account: delete it too.
- A recurring withdrawal pays an expense account that exists: create it first.
- The site takes passwords of 16 characters or more on its forms; the default accounts sign in with the workspace's
  shared password all the same (it is set by the build, not typed into a form).
- There is no import of a file in the site itself; the export is covered instead.

## Whole features

Three features that pass on a site built with `--install --add-users`, each leaving the site as it found it:
`examples/session.feature`, `examples/spending.feature` and `examples/planning.feature`.

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For personal finance.** Start with `ch10-authentication-authorization.md` (logins, refusals and what each account
  may reach), `ch06-form-testing-recipes.md` (the fields, errors and buttons of a form) and
  `ch07-waiting-dynamic-content.md` (waiting on the site's own signals, never on the clock).
