defmodule ExpenseTrackerWeb.ExpenseLiveTest do
  use ExpenseTrackerWeb.ConnCase

  import Phoenix.LiveViewTest
  import ExpenseTracker.ExpensesFixtures
  import ExpenseTracker.CategoriesFixtures

  defp create_expense(_) do
    expense = expense_fixture()
    %{expense: expense}
  end

  defp create_category(_) do
    category = category_fixture()
    %{category: category}
  end

  describe "Index" do
    setup [:create_expense, :create_category]

    test "lists all expenses", %{conn: conn, expense: expense} do
      {:ok, _index_live, html} = live(conn, ~p"/expenses")

      assert html =~ "List of Expenses"
      assert html =~ expense.description
    end

    test "deletes expense in listing", %{conn: conn, expense: expense} do
      {:ok, index_live, _html} = live(conn, ~p"/expenses")

      assert index_live |> element("#expenses-#{expense.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#expenses-#{expense.id}")
    end
  end

  describe "Show" do
    setup [:create_expense]

    test "displays expense", %{conn: conn, expense: expense} do
      {:ok, _show_live, html} = live(conn, ~p"/expenses/#{expense}")

      assert html =~ "Show Expense"
      assert html =~ expense.description
    end
  end

  describe "New" do
    setup [:create_category]

    test "renders new expense form", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/expenses")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Expense")
               |> render_click()
               |> follow_redirect(conn, ~p"/expenses/new")

      assert render(form_live) =~ "New Expense"
      assert render(form_live) =~ "Select category"
      assert has_element?(form_live, "#expense-form")
    end
  end

  describe "Edit" do
    setup [:create_expense]

    test "updates expense", %{conn: conn, expense: expense} do
      {:ok, index_live, _html} = live(conn, ~p"/expenses")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#expenses-#{expense.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/expenses/#{expense}/edit")

      assert render(form_live) =~ "Edit Expense"

      # Update expense form
      update_attrs = %{
        "description" => "updated description",
        "date" => "2025-08-24T01:15:00",
        "notes" => "updated notes"
      }

      form_live
      |> form("#expense-form", expense: update_attrs)
      |> render_change()

      assert {:ok, index_live, _html} =
               form_live
               |> form("#expense-form", expense: update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/expenses")

      html = render(index_live)
      assert html =~ "Expense updated successfully"
      assert html =~ "updated description"
    end
  end

  describe "Form - New" do
    setup [:create_category]

    test "renders new expense form", %{conn: conn} do
      {:ok, form_live, html} = live(conn, ~p"/expenses/new")

      assert html =~ "New Expense"
      assert html =~ "Use this form to manage expense records"
      assert has_element?(form_live, "#expense-form")
      assert html =~ "Select category"
    end

    test "validates required fields on new expense form", %{conn: conn} do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/new")

      assert form_live
             |> form("#expense-form", expense: %{description: "", date: "", notes: ""})
             |> render_change() =~ "can&#39;t be blank"
    end

    test "displays category dropdown and amount form", %{conn: conn} do
      {:ok, form_live, html} = live(conn, ~p"/expenses/new")

      # Should show dropdown for category selection
      assert html =~ "Select category"
      # Should show amount input form
      assert has_element?(form_live, "form[phx-change='validate'][phx-submit='save']")
      # Should show expense form
      assert has_element?(form_live, "#expense-form")
    end

    test "handles category selection event", %{conn: conn, category: category} do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/new")

      # Simulate category selection
      form_live
      |> render_hook("category", %{
        "name" => category.name,
        "id" => category.id,
        "monthly_budget" => category.monthly_budget,
        "total_spent" => 0
      })

      html = render(form_live)
      assert html =~ category.name
    end

    # test "validates amount input", %{conn: conn, category: category} do
    #   {:ok, form_live, _html} = live(conn, ~p"/expenses/new")

    #   # Select category first
    #   form_live
    #   |> render_hook("category", %{
    #     "name" => category.name,
    #     "id" => category.id,
    #     "monthly_budget" => category.monthly_budget,
    #     "total_spent" => 0
    #   })

    #   # Test invalid amount (use specific form selector)
    #   form_live
    #   |> form("form[phx-change='validate'][phx-submit='save']",
    #     amount_check: %{amount: "invalid"}
    #   )
    #   |> render_change()

    #   # Test valid amount (use specific form selector)
    #   result =
    #     form_live
    #     |> form("form[phx-change='validate'][phx-submit='save']", amount_check: %{amount: "100"})
    #     |> render_change()

    #   assert result
    # end

    test "handles cancel button on new expense form", %{conn: conn} do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/new")

      assert {:ok, index_live, _html} =
               form_live
               |> element("a", "Cancel")
               |> render_click()
               |> follow_redirect(conn, ~p"/expenses")

      assert render(index_live) =~ "List of Expenses"
    end
  end

  describe "Form - Edit" do
    setup [:create_expense]

    test "renders edit expense form", %{conn: conn, expense: expense} do
      {:ok, form_live, html} = live(conn, ~p"/expenses/#{expense}/edit")

      assert html =~ "Edit Expense"
      assert html =~ "Use this form to manage expense records"
      assert has_element?(form_live, "#expense-form")

      # Check that form is pre-populated
      assert html =~ expense.description
      assert html =~ expense.notes
    end

    test "validates required fields on edit expense form", %{conn: conn, expense: expense} do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/#{expense}/edit")

      assert form_live
             |> form("#expense-form", expense: %{description: "", date: ""})
             |> render_change() =~ "can&#39;t be blank"
    end

    test "updates expense with valid data", %{conn: conn, expense: expense} do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/#{expense}/edit")

      update_attrs = %{
        description: "Updated Expense Description",
        date: "2025-08-25T14:30:00",
        notes: "Updated notes"
      }

      assert {:ok, index_live, _html} =
               form_live
               |> form("#expense-form", expense: update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/expenses")

      html = render(index_live)
      assert html =~ "Expense updated successfully"
      assert html =~ "Updated Expense Description"
    end

    test "updates expense and returns to show when return_to=show", %{
      conn: conn,
      expense: expense
    } do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/#{expense}/edit?return_to=show")

      update_attrs = %{
        description: "Updated Show Expense",
        date: "2025-08-25T14:30:00",
        notes: "Updated for show"
      }

      assert {:ok, show_live, _html} =
               form_live
               |> form("#expense-form", expense: update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/expenses/#{expense}")

      html = render(show_live)
      assert html =~ "Expense updated successfully"
      assert html =~ "Updated Show Expense"
    end

    test "handles cancel button on edit expense form", %{conn: conn, expense: expense} do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/#{expense}/edit")

      assert {:ok, index_live, _html} =
               form_live
               |> element("a", "Cancel")
               |> render_click()
               |> follow_redirect(conn, ~p"/expenses")

      assert render(index_live) =~ "List of Expenses"
    end

    test "handles cancel with return_to=show", %{conn: conn, expense: expense} do
      {:ok, form_live, _html} = live(conn, ~p"/expenses/#{expense}/edit?return_to=show")

      assert {:ok, show_live, _html} =
               form_live
               |> element("a", "Cancel")
               |> render_click()
               |> follow_redirect(conn, ~p"/expenses/#{expense}")

      assert render(show_live) =~ "Expense"
    end

    # test "shows pre-filled amount when editing", %{conn: conn, expense: expense} do
    #   {:ok, _form_live, html} = live(conn, ~p"/expenses/#{expense}/edit")

    #   # Should show the current amount in the amount form
    #   expected_amount =
    #     ExpenseTrackerWeb.ExpenseLive.ExpenseComponents.get_amount(expense.amount)

    #   assert html =~ expected_amount || "100"
    # end
  end

  describe "Show - Enhanced" do
    setup [:create_expense]

    test "displays expense details", %{conn: conn, expense: expense} do
      {:ok, _show_live, html} = live(conn, ~p"/expenses/#{expense}")

      assert html =~ "Show Expense"
      assert html =~ expense.id
      assert html =~ expense.description
      assert html =~ expense.notes
      # Should display the formatted amount
      assert html =~ "100"
    end

    test "has edit button that navigates to edit form", %{conn: conn, expense: expense} do
      {:ok, show_live, _html} = live(conn, ~p"/expenses/#{expense}")

      assert {:ok, form_live, _html} =
               show_live
               |> element("a", "Edit expense")
               |> render_click()
               |> follow_redirect(conn, ~p"/expenses/#{expense}/edit?return_to=show")

      assert render(form_live) =~ "Edit Expense"
    end

    # test "has back button that navigates to expenses index", %{conn: conn, expense: expense} do
    #   {:ok, show_live, _html} = live(conn, ~p"/expenses/#{expense}")

    #   assert {:ok, index_live, _html} =
    #            show_live
    #            |> element("button")
    #            |> render_click()
    #            |> follow_redirect(conn, ~p"/expenses")

    #   assert render(index_live) =~ "List of Expenses"
    # end

    # test "displays formatted date", %{conn: conn, expense: expense} do
    #   {:ok, _show_live, html} = live(conn, ~p"/expenses/#{expense}")

    #   # Should display the expense date
    #   assert html =~ "2025-08-23 01:15:00"
    # end
  end
end
