Feature: Signing in, and what each account reaches
  Scenario: An account signs in with the form and out again
    When I log in as "member" with the login form
    Then I should be logged in as "member"
    When I log out
    Then I should not be logged in

  Scenario: A wrong password is refused
    When I log in with the email "member@example.com" and the password "Not-the-password-123"
    Then the login should be refused with "These credentials do not match our records."

  Scenario: Only the owner reaches the system settings
    Given I am a logged in user with the "member" user
    Then I should be kept out of the system settings
    Given I am a logged in user with the "administrator" user
    Then I should reach the system settings
