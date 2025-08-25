defmodule ExpenseTrackerWeb.ExpenseLive.Form do
  require Logger
  use ExpenseTrackerWeb, :live_view

  alias ExpenseTracker.Categories
  alias ExpenseTracker.Expenses
  alias ExpenseTracker.Expenses.Expense
  alias ExpenseTrackerWeb.ExpenseLive.ExpenseComponents

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage expense records in your database.</:subtitle>
      </.header>

      <div class="flex items-end">
        <ExpenseComponents.dropdown category_list={@category_list} selected={@selected} />
        <ExpenseComponents.show_total_budget category={@category} name={@selected} />
      </div>
      <.form for={@amount_check} phx-change="validate" phx-submit="save">
        <%!-- amount --%>
        <.input field={@amount_check[:amount]} type="text" label="amount" />
      </.form>
      <.form for={@form} id="expense-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:description]} type="text" label="Description" />
        <.input field={@form[:date]} type="datetime-local" label="Date" />
        <.input field={@form[:notes]} type="text" label="Notes" />
        <footer>
          <.button
            :if={@selected && @amount && @amount_check.errors == []}
            phx-disable-with="Saving..."
            variant="primary"
          >
            Save Expense
          </.button>
          <.button navigate={return_path(@return_to, @expense)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> assign(:category_list, Categories.get_categories_with_total_spent())
     |> assign(category: nil, total_budget: 0)
     |> assign(
       :amount_check,
       to_form(%{"amount" => nil}, as: :amount_check)
     )
     |> assign(:amount, nil)
     |> assign(selected: nil)
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    expense = Expenses.get_expense!(id)
    # Logger.warning(edit_expense: expense)

    categories = Categories.get_categories_with_total_spent()
    category = Enum.find(categories, &(&1.id == expense.category_id))
    # ExpenseComponents.get_amount(expense.amount)
    new_cate = %{
      "id" => category.id,
      "name" => category.name,
      "total_spent" => category.total_spent,
      "monthly_budget" => category.monthly_budget
    }

    # Logger.warning(category: new_cate)

    socket
    |> assign(:page_title, "Edit Expense")
    |> assign(:expense, expense)
    |> assign(:category_list, categories)
    |> assign(:category, new_cate)
    |> assign(
      :amount_check,
      to_form(%{"amount" => ExpenseComponents.get_amount(expense.amount)}, as: :amount_check)
    )
    |> assign(:amount, ExpenseComponents.get_amount(expense.amount))
    |> assign(:selected, category.name)
    |> assign(:form, to_form(Expenses.change_expense(expense)))
  end

  defp apply_action(socket, :new, _params) do
    expense = %Expense{}

    socket
    |> assign(:page_title, "New Expense")
    |> assign(:expense, expense)
    |> assign(:form, to_form(Expenses.change_expense(expense)))
  end

  @impl true
  def handle_event("validate", %{"expense" => expense_params}, socket) do
    changeset = Expenses.change_expense(socket.assigns.expense, expense_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("validate", %{"amount_check" => %{"amount" => amount}} = _params, socket) do
    amount_max_limit =
      if socket.assigns.category do
        socket.assigns.category["monthly_budget"]
      else
        0
      end

    {:noreply,
     socket
     |> assign(amount: amount)
     |> assign(
       amount_check:
         to_form(socket.assigns.amount_check,
           action: :validate,
           errors: ExpenseComponents.validate_amount(amount, amount_max_limit)
         )
     )}
  end

  def handle_event("save", %{"expense" => expense_params}, socket) do
    save_expense(socket, socket.assigns.live_action, expense_params)
  end

  def handle_event(
        "category",
        %{"monthly_budget" => monthly_budget, "name" => name} = category_params,
        socket
      ) do
    {:noreply,
     assign(socket, selected: name, total_budget: monthly_budget, category: category_params)}
  end

  def handle_event(event, params, socket) do
    Logger.warning(event: event, params: params)
    {:noreply, socket}
  end

  defp save_expense(socket, :edit, expense_params) do
    case Expenses.update_expense(socket.assigns.expense, expense_params) do
      {:ok, expense} ->
        {:noreply,
         socket
         |> put_flash(:info, "Expense updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, expense))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_expense(socket, :new, expense_params) do
    expense_params = merge_expense_params(socket, expense_params)

    case Expenses.create_expense(socket.assigns.category, expense_params) do
      {:ok, expense} ->
        {:noreply,
         socket
         |> put_flash(:info, "Expense created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, expense))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}

      any ->
        Logger.error(inspect(any))
        {:noreply, socket}
    end
  end

  def merge_expense_params(socket, params) do
    amount =
      socket.assigns.amount
      |> Decimal.new()
      |> Decimal.to_string(:normal)

    Map.put(params, "amount", %{"amount" => amount, "currency" => "USD"})
  end

  defp return_path("index", _expense), do: ~p"/expenses"
  defp return_path("show", expense), do: ~p"/expenses/#{expense}"
end
