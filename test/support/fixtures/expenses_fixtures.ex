defmodule ExpenseTracker.ExpensesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `ExpenseTracker.Expenses` context.
  """

  @doc """
  Generate a expense.
  """
  def expense_fixture(attrs \\ %{}) do
    {:ok, expense} =
      attrs
      |> Enum.into(%{
        amount: %{},
        date: ~N[2025-08-23 01:15:00],
        description: "some description",
        notes: "some notes"
      })
      |> ExpenseTracker.Expenses.create_expense()

    expense
  end
end
