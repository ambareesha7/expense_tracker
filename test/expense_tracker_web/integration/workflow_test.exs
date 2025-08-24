defmodule ExpenseTrackerWeb.WorkflowTest do
  use ExpenseTrackerWeb.ConnCase

  describe "basic workflow checks" do
    test "can create and access basic records", %{conn: _conn} do
      # Create a category
      category =
        ExpenseTracker.CategoriesFixtures.category_fixture(%{
          name: "Test Category",
          description: "Test Description",
          monthly_budget: 300
        })

      # Create an expense
      expense = ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id)

      # Verify they exist
      assert ExpenseTracker.Categories.get_category!(category.id)
      assert ExpenseTracker.Expenses.get_expense!(expense.id)
    end

    test "budget calculations work correctly", %{conn: _conn} do
      # Create category with budget
      category =
        ExpenseTracker.CategoriesFixtures.category_fixture(%{
          name: "Budget Category",
          monthly_budget: 1000
        })

      # Add some expenses to this category
      ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id, %{
        "description" => "First expense",
        "amount" => %{"amount" => 300, "currency" => "USD"}
      })

      ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id, %{
        "description" => "Second expense",
        "amount" => %{"amount" => 250, "currency" => "USD"}
      })

      # Get categories with totals
      categories = ExpenseTracker.Categories.get_categories_with_total_spent()
      test_category = Enum.find(categories, &(&1.id == category.id))

      assert test_category.total_spent == 550.0
    end

    test "relationships work correctly", %{conn: _conn} do
      category = ExpenseTracker.CategoriesFixtures.category_fixture()
      expense = ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id)

      # Verify the relationship exists
      loaded_expense = ExpenseTracker.Expenses.get_expense!(expense.id)
      assert loaded_expense.category_id == category.id

      # Test with expenses preloaded
      category_with_expenses = ExpenseTracker.Categories.get_category_with_expenses!(category.id)
      assert Enum.any?(category_with_expenses.expenses, &(&1.id == expense.id))
    end
  end
end
