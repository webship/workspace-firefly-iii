Feature: Planning
  Background:
    Given I am a logged in user with the "member" user

  Scenario: A budget for food
    When I create the budget "Webship test Food"
    And I plan "200" for the budget "Webship test Food" this period
    Then the budget "Webship test Food" should have "€200.00" planned this period
    When I delete the budget "Webship test Food" for good
    Then the list of budgets should not show "Webship test Food"

  Scenario: A piggy bank for a holiday
    When I create the piggy bank "Webship test Holiday" with:
      | Target amount      | 300              |
      | Save on account(s) | Everyday account |
    And I put "50" into the piggy bank "Webship test Holiday"
    Then the piggy bank "Webship test Holiday" should have "€50.00" saved
    When I delete the piggy bank "Webship test Holiday" for good
