defmodule ExpenseTrackerWeb.CategoryLive.Index do
  require Logger
  use ExpenseTrackerWeb, :live_view

  alias ExpenseTracker.Categories
  alias ExpenseTrackerWeb.ExpenseLive.ExpenseComponents

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:actions>
          <.button navigate={~p"/expenses"} variant="primary">
            View expenses
          </.button>
          <.button variant="primary" navigate={~p"/categories/new"}>
            <.icon name="hero-plus" /> New Category
          </.button>
        </:actions>
      </.header>

      <.table
        id="categories"
        rows={@streams.categories}
        row_click={
          fn {_id, category} ->
            JS.navigate(~p"/categories/#{category}")
          end
        }
      >
        <:col :let={{_id, category}} label="Name">{category.name}</:col>
        <:col :let={{_id, category}} label="Description">{category.description}</:col>
        <:col :let={{_id, category}} label="Total spent">{category.total_spent}</:col>
        <:col :let={{_id, category}} label="Monthly budget">{category.monthly_budget}</:col>
        <:col :let={{_id, category}} label="Percentage">
          <p>{calculate_percentage(category.total_spent, category.monthly_budget)}%</p>
          <progress
            class="progress progress-info w-46"
            value={calculate_percentage(category.total_spent, category.monthly_budget)}
            max={100}
          >
          </progress>
        </:col>
        <%!-- <:action :let={{_id, category}}>
          <div class="sr-only">
            <.link navigate={~p"/categories/#{category}"}>Show</.link>
          </div>
          <.link navigate={~p"/categories/#{category}/edit"}>Edit</.link>
        </:action> --%>
        <%!-- <:action :let={{id, category}}>
          <.link
            phx-click={JS.push("delete", value: %{id: category.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action> --%>
      </.table>
      <div class="flex flex-col ">
        <div class="divider divider-primary">Recent Expenses</div>

        <ExpenseComponents.expenses_table streams={@streams} show_actions={false} />
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "List of Categories")
     # |> stream(:categories, Categories.list_categories())
     |> stream(:expenses, ExpenseTracker.Expenses.list_recent_expenses())
     |> stream(:categories, Categories.get_categories_with_total_spent())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    category = Categories.get_category!(id)
    {:ok, _} = Categories.delete_category(category)

    {:noreply, stream_delete(socket, :categories, category)}
  end

  defp calculate_percentage(spent, budget) when budget > 0 do
    (spent / budget * 100) |> min(100) |> round()
  end

  defp calculate_percentage(_spent, _budget), do: 0
end
