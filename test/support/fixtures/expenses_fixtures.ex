defmodule ExpenseTracker.ExpensesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `ExpenseTracker.Expenses` context.
  """

  import ExpenseTracker.CategoriesFixtures

  @doc """
  Generate a expense with default category.
  """
  def expense_fixture(attrs \\ %{}) do
    category = category_fixture()
    expense_fixture_with_category(category.id, attrs)
  end

  @doc """
  Generate a expense with a specific category ID.
  """
  def expense_fixture_with_category(category_id, attrs \\ %{}) do
    {:ok, expense} =
      ExpenseTracker.Expenses.create_expense(
        %{"id" => category_id},
        Enum.into(attrs, %{
          "amount" => %{"amount" => 100, "currency" => "USD"},
          "date" => ~N[2025-08-23 01:15:00],
          "description" => "some description",
          "notes" => "some notes"
        })
      )

    expense
  end
end
