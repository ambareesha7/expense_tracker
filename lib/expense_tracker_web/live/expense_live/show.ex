defmodule ExpenseTrackerWeb.ExpenseLive.Show do
  use ExpenseTrackerWeb, :live_view

  alias ExpenseTracker.Expenses
  alias ExpenseTrackerWeb.ExpenseLive.ExpenseComponents

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Expense
        <div class="badge badge-dash badge-primary text-xl font-semibold">
          {@expense.id}
        </div>
        <:subtitle>This is a expense record from your records.</:subtitle>
        <:actions>
          <.button navigate={~p"/expenses"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/expenses/#{@expense}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit expense
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Description">{@expense.description}</:item>
        <:item title="Amount">{ExpenseComponents.get_amount(@expense.amount)}</:item>
        <:item title="Date">{@expense.date}</:item>
        <:item title="Notes">{@expense.notes}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Expense")
     |> assign(:expense, Expenses.get_expense!(id))}
  end
end
