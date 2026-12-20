Feature: Spending and moving money
  Background:
    Given I am a logged in user with the "member" user

  Scenario: A lunch is paid from the everyday account
    When I record a withdrawal "Webship test Lunch" of "12.50" from "Everyday account" to "Webship test Corner shop"
    Then the transaction "Webship test Lunch" should move "€12.50" from "Everyday account" to "Webship test Corner shop"
    And the asset account "Everyday account" should hold "€1,487.50"
    When I delete the transaction "Webship test Lunch" for good
    And I delete the expense account "Webship test Corner shop" for good
    Then the asset account "Everyday account" should hold "€1,500.00"

  Scenario: A weekly shop split in two
    When I record a split withdrawal "Webship test Weekly shop" from "Everyday account" with these parts:
      | description        | amount | to                  |
      | Webship test Bread | 3.20   | Webship test Bakery |
      | Webship test Milk  | 1.80   | Webship test Dairy  |
    Then the transaction "Webship test Weekly shop" should have 2 parts
    When I delete the transaction "Webship test Weekly shop" for good
    And I delete the expense account "Webship test Bakery" for good
    And I delete the expense account "Webship test Dairy" for good
