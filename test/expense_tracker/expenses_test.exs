defmodule ExpenseTracker.ExpensesTest do
  use ExpenseTracker.DataCase

  alias ExpenseTracker.Expenses

  describe "expenses" do
    alias ExpenseTracker.Expenses.Expense

    import ExpenseTracker.ExpensesFixtures

    @invalid_attrs %{"date" => nil, "description" => nil, "amount" => nil, "notes" => nil}

    test "list_expenses/0 returns all expenses" do
      expense = expense_fixture()
      assert Expenses.list_expenses() == [expense]
    end

    test "get_expense!/1 returns the expense with given id" do
      expense = expense_fixture()
      assert Expenses.get_expense!(expense.id) == expense
    end

    test "create_expense/1 with valid data creates a expense" do
      category = ExpenseTracker.CategoriesFixtures.category_fixture()

      valid_attrs = %{
        "date" => ~N[2025-08-23 01:15:00],
        "description" => "some description",
        "amount" => %{"amount" => 100, "currency" => "USD"},
        "notes" => "some notes"
      }

      assert {:ok, %Expense{} = expense} =
               Expenses.create_expense(%{"id" => category.id}, valid_attrs)

      assert expense.date == ~N[2025-08-23 01:15:00]
      assert expense.description == "some description"
      assert expense.amount == %{"amount" => 100, "currency" => "USD"}
      assert expense.notes == "some notes"
      assert expense.category_id == category.id
    end

    test "create_expense/1 with invalid data returns error changeset" do
      category = ExpenseTracker.CategoriesFixtures.category_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Expenses.create_expense(%{"id" => category.id}, @invalid_attrs)
    end

    test "update_expense/2 with valid data updates the expense" do
      expense = expense_fixture()

      update_attrs = %{
        "date" => ~N[2025-08-24 01:15:00],
        "description" => "some updated description",
        "amount" => %{"amount" => 200, "currency" => "USD"},
        "notes" => "some updated notes"
      }

      assert {:ok, %Expense{} = expense} = Expenses.update_expense(expense, update_attrs)
      assert expense.date == ~N[2025-08-24 01:15:00]
      assert expense.description == "some updated description"
      assert expense.amount == %{"amount" => 200, "currency" => "USD"}
      assert expense.notes == "some updated notes"
    end

    test "update_expense/2 with invalid data returns error changeset" do
      expense = expense_fixture()
      assert {:error, %Ecto.Changeset{}} = Expenses.update_expense(expense, @invalid_attrs)
      assert expense == Expenses.get_expense!(expense.id)
    end

    test "delete_expense/1 deletes the expense" do
      expense = expense_fixture()
      assert {:ok, %Expense{}} = Expenses.delete_expense(expense)
      assert_raise Ecto.NoResultsError, fn -> Expenses.get_expense!(expense.id) end
    end

    test "change_expense/1 returns a expense changeset" do
      expense = expense_fixture()
      assert %Ecto.Changeset{} = Expenses.change_expense(expense)
    end

    test "list_recent_expenses/0 returns recent expenses in ascending order" do
      category = ExpenseTracker.CategoriesFixtures.category_fixture()

      # Create multiple expenses with different timestamps
      {:ok, expense1} =
        ExpenseTracker.Expenses.create_expense(
          %{"id" => category.id},
          %{
            "description" => "first expense",
            "date" => ~N[2025-08-23 01:15:00],
            "amount" => %{"amount" => 100, "currency" => "USD"},
            "notes" => "first notes"
          }
        )

      # Wait to ensure different timestamps
      :timer.sleep(10)

      {:ok, _expense2} =
        ExpenseTracker.Expenses.create_expense(
          %{"id" => category.id},
          %{
            "description" => "second expense",
            "date" => ~N[2025-08-24 01:15:00],
            "amount" => %{"amount" => 200, "currency" => "USD"},
            "notes" => "second notes"
          }
        )

      recent_expenses = Expenses.list_recent_expenses()

      assert length(recent_expenses) >= 2
      # Should be in ascending order by inserted_at
      first_expense = List.first(recent_expenses)
      assert first_expense.id == expense1.id
    end

    test "list_recent_expenses/0 limits results to 10" do
      category = ExpenseTracker.CategoriesFixtures.category_fixture()

      # Create 12 expenses
      for i <- 1..12 do
        ExpenseTracker.Expenses.create_expense(
          %{"id" => category.id},
          %{
            "description" => "expense #{i}",
            "date" => ~N[2025-08-23 01:15:00],
            "amount" => %{"amount" => i * 10, "currency" => "USD"},
            "notes" => "notes #{i}"
          }
        )
      end

      recent_expenses = Expenses.list_recent_expenses()
      assert length(recent_expenses) == 10
    end
  end
end
