defmodule ExpenseTrackerWeb.ExpenseLive.ExpenseComponents do
  use ExpenseTrackerWeb, :html

  def expenses_table(assigns) do
    ~H"""
    <.table
      id="expenses"
      rows={@streams.expenses}
      row_click={
        if(@show_actions, do: fn {_id, expense} -> JS.navigate(~p"/expenses/#{expense}") end)
      }
    >
      <:col :let={{_id, expense}} label="Description">{expense.description}</:col>
      <:col :let={{_id, expense}} label="Amount">
        {get_amount(expense.amount)}
      </:col>
      <:col :let={{_id, expense}} label="Date">{expense.date}</:col>
      <:col :let={{_id, expense}} label="Notes">{expense.notes}</:col>
      <:action :let={{_id, expense}} :if={@show_actions}>
        <div class="sr-only">
          <.link navigate={~p"/expenses/#{expense}"}>Show</.link>
        </div>
        <.link navigate={~p"/expenses/#{expense}/edit"}>Edit</.link>
      </:action>
      <:action :let={{id, expense}} :if={@show_actions}>
        <.link
          phx-click={JS.push("delete", value: %{id: expense.id}) |> hide("##{id}")}
          data-confirm="Are you sure?"
        >
          Delete
        </.link>
      </:action>
    </.table>
    """
  end

  def dropdown(assigns) do
    ~H"""
    <%!-- dropdown - 1 --%>
    <div class="relative flex items-start">
      <button
        class=" hover:bg-violet-100 active:bg-violet-700 dark:hover:bg-gray-800 focus:bg-violet-100
       justify-center items-center p-0 "
        phx-click={JS.toggle(to: "#dropdown1", in: "fade-in-scale", out: "fade-out-scale")}
        phx-click-away={JS.hide(to: "#dropdown1")}
        phx-keydown={JS.hide(to: "#dropdown1")}
        phx-key="escape"
      >
        <div class="flex">
          <span class="px-2">{@selected || "Select category"}</span>
          <%!-- hero icons--%>
          <.icon name="hero-chevron-down" class="p-0" />
        </div>
      </button>
    </div>
    <div id="dropdown1" class="absolute mt-[2%] hidden bg-violet-100 dark:bg-gray-800 rounded-lg py-2">
      <div
        :for={value <- @category_list}
        phx-click={
          JS.push("category",
            value: %{
              name: value.name,
              id: value.id,
              monthly_budget: value.monthly_budget,
              total_spent: value.total_spent
            }
          )
        }
        class=" p-2 hover:bg-violet-500 active:bg-violet-700"
      >
        {value.name}
      </div>
    </div>
    """
  end

  def show_total_expenses(assigns) do
    ~H"""
    <div class="stats shadow">
      <div class="stat">
        <div class="stat-title">Total Expenses</div>
        <div class="stat-value">{@total_expenses}</div>
      </div>
    </div>
    """
  end

  def show_total_budget(assigns) do
    ~H"""
    <div class="stats stats-vertical lg:stats-horizontal shadow">
      <div class="stat">
        <div class="stat-title">Monthly Budget</div>
        <div class="stat-value">${@category["monthly_budget"]}</div>
      </div>
      <div class="stat">
        <div class="stat-title">Total spent</div>
        <div class="stat-value text-warning">{@category["total_spent"]}</div>
      </div>
      <div class="stat">
        <div class="stat-title">Remaining</div>
        <div class="stat-value">{get_remaining_amount(@category)}</div>
      </div>
    </div>
    """
  end

  def get_amount(amount) when is_map(amount) do
    Map.get(amount, "amount", "0")
    # |> String.to_integer()
  end

  def get_amount(_amount) do
    "0"
  end

  def get_remaining_amount(nil), do: 0

  def get_remaining_amount(category) do
    total_spent = Map.get(category, "total_spent", 0)
    monthly_budget = Map.get(category, "monthly_budget", 0)
    # |> String.to_integer()
    monthly_budget - total_spent
  end

  def get_error_msg(error), do: [amount: {error, []}]

  def validate_amount(amount, amount_max_limit) do
    case validate_string_to_amount(amount) do
      {:error, error} ->
        error

      {:ok, amount} when amount > 0 and amount < amount_max_limit + 1 ->
        []

      _ ->
        get_error_msg("Amount should be between 1 and #{amount_max_limit}")
    end
  end

  def validate_number(amount) do
    if String.contains?(amount, ".") do
      String.to_float(amount)
    else
      String.to_integer(amount)
    end
  end

  def validate_string_to_amount(amount) do
    number_regex = ~r/^\d+(\.\d+)?$/
    # text_regex = ~r/[a-zA-Z]/

    cond do
      Regex.match?(number_regex, amount) ->
        # "Amount contains valid number: #{amount}"
        {:ok, validate_number(amount)}

      true ->
        # "Amount format not recognized: #{amount}"
        {:error, get_error_msg("add a valid number")}
    end
  end
end
