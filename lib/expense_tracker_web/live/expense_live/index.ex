defmodule ExpenseTrackerWeb.ExpenseLive.Index do
  require Logger
  use ExpenseTrackerWeb, :live_view

  alias ExpenseTracker.Expenses
  alias ExpenseTrackerWeb.ExpenseLive.ExpenseComponents

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:actions>
          <.button navigate={~p"/categories"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/expenses/new"}>
            <.icon name="hero-plus" /> New Expense
          </.button>
        </:actions>
      </.header>

      <ExpenseComponents.expenses_table streams={@streams} show_actions={true} />

      <ExpenseComponents.show_total_expenses total_expenses={@expenses_total} />
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    expenses = Expenses.list_expenses()

    expenses_total =
      get_total_expenses(expenses)

    {:ok,
     socket
     |> assign(:page_title, "List of Expenses")
     |> assign(:expenses_total, expenses_total)
     |> stream(:expenses, expenses)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    expense = Expenses.get_expense!(id)
    {:ok, _} = Expenses.delete_expense(expense)
    expenses = Expenses.list_expenses()
    expenses_total = get_total_expenses(expenses)

    {:noreply,
     socket
     |> stream_delete(:expenses, expense)
     |> assign(:expenses_total, expenses_total)}
  end

  def get_total_expenses([]), do: 0

  def get_total_expenses(expenses) do
    Enum.reduce(expenses, 0, fn expense, acc ->
      Decimal.add(acc, Decimal.new(expense.amount["amount"]))
    end)
    |> Decimal.to_string(:normal)
  end
end
