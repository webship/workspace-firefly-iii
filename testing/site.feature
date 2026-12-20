Feature: The site answers, its accounts sign in, and each sees its own money
  As the owner of the personal finance site
  I want the sign-in, each default account and its starting money to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The accounts are the default ones (cmd-tools-firefly-iii-artisan.sh --add-users); a scenario logs in by a handle of
  # the users registry in cucumber.js, so no password is written here. It passes on a site built with --install
  # --add-users (each account with the made-up starting money of the step pack).

  @critical
  Scenario: A visitor is sent to the sign-in form
    Given I am an anonymous user
    Then I should not be logged in
    And I should see the sign-in form

  Scenario: An account signs in through the form and out again
    When I log in as "member" with the login form
    Then I should be logged in as "member"
    When I log out
    Then I should not be logged in

  Scenario: Each account sees its own starting money
    Given I am a logged in user with the "member" user
    Then the asset account "Everyday account" should hold "€1,500.00"
    And the asset account "Everyday account savings account" should hold "€500.00"
    And the dashboard should show the "Everyday account" box

  Scenario: Only the owner reaches the system settings
    Given I am a logged in user with the "member" user
    Then I should be kept out of the system settings
    Given I am a logged in user with the "administrator" user
    Then I should reach the system settings
    And new sign-ups should be closed
