Feature: The Firefly III plugin on the dashboard
  Once the plugin is activated and installed, the sites folders offer the personal finance builder,
  each AI folder lists the items of its kind the plugin ships, and Settings lists the plugin with
  what it ships.

  # Settings lists every plugin that was added; the package and what the plugin ships are on its own page.
  Scenario: Settings lists the plugin, and its own page names its package and what it ships
    Given I am on "/settings"
     Then I should see "Firefly III"
     When I go to "/settings/plugin/firefly-iii"
     Then I should see "@webship.co/workspace-firefly-iii"
      And I should see "cmd-firefly-iii-project.sh"
      And I should see "firefly-iii-site-builder"

  Scenario: A sites folder offers the personal finance builder
    Given I am on "/dev"
     Then "option[value='cmd-firefly-iii-project.sh']" should be attached

  # The AI folders are searched by name: with every plugin on, a folder lists more than one page of items.
  Scenario: The AI Agents folder lists the agents the plugin ships
    Given I am on "/ai-agents?q=firefly-iii-"
     Then I should see "firefly-iii-site-builder"
      And I should see "firefly-iii-tester"

  Scenario: The AI Skills folder lists the skill the plugin ships
    Given I am on "/ai-skills?q=firefly-iii-scenarios"
     Then I should see "firefly-iii-scenarios"

  Scenario: The AI Commands folder lists the command the plugin ships
    Given I am on "/ai-commands?q=firefly-iii-test"
     Then I should see "firefly-iii-test"

  Scenario: The AI Prompts folder lists the prompts the plugin ships
    Given I am on "/ai-prompts?q=firefly-iii-"
     Then I should see "firefly-iii-build-and-test"
      And I should see "firefly-iii-scenarios-for-an-area"
