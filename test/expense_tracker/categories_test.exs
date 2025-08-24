defmodule ExpenseTracker.CategoriesTest do
  use ExpenseTracker.DataCase

  alias ExpenseTracker.Categories

  describe "categories" do
    alias ExpenseTracker.Categories.Category

    import ExpenseTracker.CategoriesFixtures

    @invalid_attrs %{name: nil, description: nil, monthly_budget: nil}

    test "list_categories/0 returns all categories" do
      category = category_fixture()
      assert Categories.list_categories() == [category]
    end

    test "get_category!/1 returns the category with given id" do
      category = category_fixture()
      assert Categories.get_category!(category.id) == category
    end

    test "create_category/1 with valid data creates a category" do
      valid_attrs = %{name: "some name", description: "some description", monthly_budget: 42}

      assert {:ok, %Category{} = category} = Categories.create_category(valid_attrs)
      assert category.name == "some name"
      assert category.description == "some description"
      assert category.monthly_budget == 42
    end

    test "create_category/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Categories.create_category(@invalid_attrs)
    end

    test "update_category/2 with valid data updates the category" do
      category = category_fixture()

      update_attrs = %{
        name: "some updated name",
        description: "some updated description",
        monthly_budget: 43
      }

      assert {:ok, %Category{} = category} = Categories.update_category(category, update_attrs)
      assert category.name == "some updated name"
      assert category.description == "some updated description"
      assert category.monthly_budget == 43
    end

    test "update_category/2 with invalid data returns error changeset" do
      category = category_fixture()
      assert {:error, %Ecto.Changeset{}} = Categories.update_category(category, @invalid_attrs)
      assert category == Categories.get_category!(category.id)
    end

    test "delete_category/1 deletes the category" do
      category = category_fixture()
      assert {:ok, %Category{}} = Categories.delete_category(category)
      assert_raise Ecto.NoResultsError, fn -> Categories.get_category!(category.id) end
    end

    test "change_category/1 returns a category changeset" do
      category = category_fixture()
      assert %Ecto.Changeset{} = Categories.change_category(category)
    end

    test "list_categories_with_expenses/0 returns all categories with preloaded expenses" do
      category = category_fixture()
      expense = ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id)

      categories = Categories.list_categories_with_expenses()
      category_with_expenses = Enum.find(categories, &(&1.id == category.id))

      assert category_with_expenses
      assert Enum.any?(category_with_expenses.expenses, &(&1.id == expense.id))
    end

    test "get_category_with_expenses!/1 returns the category with preloaded expenses" do
      category = category_fixture()
      expense = ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id)

      category_with_expenses = Categories.get_category_with_expenses!(category.id)

      assert category_with_expenses.id == category.id
      assert Enum.any?(category_with_expenses.expenses, &(&1.id == expense.id))
    end

    test "get_categories_with_total_spent/0 calculates total spent correctly" do
      category = category_fixture(%{monthly_budget: 500})

      ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id, %{
        "amount" => %{"amount" => 100, "currency" => "USD"}
      })

      ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id, %{
        "amount" => %{"amount" => 150, "currency" => "USD"}
      })

      categories = Categories.get_categories_with_total_spent()
      category_with_total = Enum.find(categories, &(&1.id == category.id))

      assert category_with_total
      assert category_with_total.total_spent == 250.0
    end

    test "get_categories_with_total_spent/0 handles categories with no expenses" do
      category = category_fixture()

      categories = Categories.get_categories_with_total_spent()
      category_with_total = Enum.find(categories, &(&1.id == category.id))

      assert category_with_total
      assert category_with_total.total_spent == 0.0
    end

    test "get_categories_with_total_spent/0 handles invalid amount formats gracefully" do
      category = category_fixture()
      # Create expense with invalid amount format
      {:ok, _expense} =
        ExpenseTracker.Expenses.create_expense(
          %{"id" => category.id},
          %{
            "description" => "test expense",
            "date" => ~N[2025-08-23 01:15:00],
            "amount" => %{"invalid" => "format"},
            "notes" => "test notes"
          }
        )

      categories = Categories.get_categories_with_total_spent()
      category_with_total = Enum.find(categories, &(&1.id == category.id))

      assert category_with_total
      assert category_with_total.total_spent == 0.0
    end
  end
end
