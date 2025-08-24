defmodule ExpenseTrackerWeb.ExpenseLive.ExpenseComponentsTest do
  use ExpenseTrackerWeb.ConnCase, async: true
  import Phoenix.LiveViewTest

  alias ExpenseTrackerWeb.ExpenseLive.ExpenseComponents

  describe "get_amount/1" do
    test "extracts amount from valid amount map" do
      amount_map = %{"amount" => 100, "currency" => "USD"}
      result = ExpenseComponents.get_amount(amount_map)
      assert result == 100
    end

    test "extracts string amount from amount map" do
      amount_map = %{"amount" => "150.50", "currency" => "USD"}
      result = ExpenseComponents.get_amount(amount_map)
      assert result == "150.50"
    end

    test "returns default 0 for missing amount key" do
      amount_map = %{"currency" => "USD"}
      result = ExpenseComponents.get_amount(amount_map)
      assert result == "0"
    end

    test "returns default 0 for empty map" do
      amount_map = %{}
      result = ExpenseComponents.get_amount(amount_map)
      assert result == "0"
    end

    test "returns default 0 for nil input" do
      result = ExpenseComponents.get_amount(nil)
      assert result == "0"
    end
  end

  describe "get_remaining_amount/1" do
    test "calculates remaining amount correctly" do
      category = %{"total_spent" => 300, "monthly_budget" => 500}
      result = ExpenseComponents.get_remaining_amount(category)
      assert result == 200
    end

    test "handles zero total_spent" do
      category = %{"total_spent" => 0, "monthly_budget" => 500}
      result = ExpenseComponents.get_remaining_amount(category)
      assert result == 500
    end

    test "handles equal spent and budget" do
      category = %{"total_spent" => 500, "monthly_budget" => 500}
      result = ExpenseComponents.get_remaining_amount(category)
      assert result == 0
    end

    test "handles over-budget scenario" do
      category = %{"total_spent" => 600, "monthly_budget" => 500}
      result = ExpenseComponents.get_remaining_amount(category)
      assert result == -100
    end

    test "handles missing total_spent key" do
      category = %{"monthly_budget" => 500}
      result = ExpenseComponents.get_remaining_amount(category)
      assert result == 500
    end

    test "handles missing monthly_budget key" do
      category = %{"total_spent" => 300}
      result = ExpenseComponents.get_remaining_amount(category)
      assert result == -300
    end

    test "handles nil input" do
      result = ExpenseComponents.get_remaining_amount(nil)
      assert result == 0
    end

    test "handles empty map" do
      category = %{}
      result = ExpenseComponents.get_remaining_amount(category)
      assert result == 0
    end
  end

  describe "validate_amount/2" do
    test "validates amount within limit" do
      result = ExpenseComponents.validate_amount("100", 500)
      assert result == []
    end

    test "validates amount at lower boundary" do
      result = ExpenseComponents.validate_amount("1", 500)
      assert result == []
    end

    test "validates amount at upper boundary" do
      result = ExpenseComponents.validate_amount("500", 500)
      assert result == []
    end

    test "rejects amount of zero" do
      result = ExpenseComponents.validate_amount("0", 500)
      assert result == [amount: {"Amount should be between 1 and 500", []}]
    end

    test "rejects negative amount" do
      result = ExpenseComponents.validate_amount("-10", 500)
      assert result == [amount: {"add a valid number", []}]
    end

    test "rejects amount above limit" do
      result = ExpenseComponents.validate_amount("501", 500)
      assert result == [amount: {"Amount should be between 1 and 500", []}]
    end

    test "rejects non-numeric amount" do
      result = ExpenseComponents.validate_amount("abc", 500)
      assert result == [amount: {"add a valid number", []}]
    end

    test "rejects empty string amount" do
      result = ExpenseComponents.validate_amount("", 500)
      assert result == [amount: {"add a valid number", []}]
    end

    test "validates decimal amounts" do
      result = ExpenseComponents.validate_amount("99.99", 500)
      assert result == []
    end

    test "rejects invalid decimal format" do
      result = ExpenseComponents.validate_amount("99..99", 500)
      assert result == [amount: {"add a valid number", []}]
    end
  end

  describe "validate_string_to_amount/1" do
    test "validates integer string" do
      {:ok, amount} = ExpenseComponents.validate_string_to_amount("100")
      assert amount == 100
    end

    test "validates decimal string" do
      {:ok, amount} = ExpenseComponents.validate_string_to_amount("99.50")
      assert amount == 99.5
    end

    test "validates zero" do
      {:ok, amount} = ExpenseComponents.validate_string_to_amount("0")
      assert amount == 0
    end

    test "validates zero decimal" do
      {:ok, amount} = ExpenseComponents.validate_string_to_amount("0.0")
      assert amount == 0.0
    end

    test "rejects invalid number format" do
      {:error, error} = ExpenseComponents.validate_string_to_amount("abc")
      assert error == [amount: {"add a valid number", []}]
    end

    test "rejects empty string" do
      {:error, error} = ExpenseComponents.validate_string_to_amount("")
      assert error == [amount: {"add a valid number", []}]
    end

    test "rejects multiple decimal points" do
      {:error, error} = ExpenseComponents.validate_string_to_amount("99.99.99")
      assert error == [amount: {"add a valid number", []}]
    end

    test "rejects mixed alphanumeric" do
      {:error, error} = ExpenseComponents.validate_string_to_amount("99abc")
      assert error == [amount: {"add a valid number", []}]
    end
  end

  describe "validate_number/1" do
    test "converts integer string to integer" do
      result = ExpenseComponents.validate_number("100")
      assert result == 100
    end

    test "converts decimal string to float" do
      result = ExpenseComponents.validate_number("99.50")
      assert result == 99.5
    end

    test "handles zero string" do
      result = ExpenseComponents.validate_number("0")
      assert result == 0
    end

    test "handles zero decimal string" do
      result = ExpenseComponents.validate_number("0.0")
      assert result == 0.0
    end
  end

  describe "get_error_msg/1" do
    test "formats error message correctly" do
      result = ExpenseComponents.get_error_msg("test error")
      assert result == [amount: {"test error", []}]
    end

    test "handles empty error message" do
      result = ExpenseComponents.get_error_msg("")
      assert result == [amount: {"", []}]
    end
  end

  describe "expenses_table component" do
    setup do
      category = ExpenseTracker.CategoriesFixtures.category_fixture()
      expense = ExpenseTracker.ExpensesFixtures.expense_fixture_with_category(category.id)

      %{
        category: category,
        expense: expense,
        streams: %{expenses: [{expense.id, expense}]}
      }
    end

    test "renders expenses table with actions", %{streams: streams} do
      assigns = %{streams: streams, show_actions: true}

      html =
        assigns
        |> ExpenseComponents.expenses_table()
        |> rendered_to_string()

      assert html =~ "Description"
      assert html =~ "Amount"
      assert html =~ "Date"
      assert html =~ "Notes"
      assert html =~ "Edit"
      assert html =~ "Delete"
    end

    test "renders expenses table without actions", %{streams: streams} do
      assigns = %{streams: streams, show_actions: false}

      html =
        assigns
        |> ExpenseComponents.expenses_table()
        |> rendered_to_string()

      assert html =~ "Description"
      assert html =~ "Amount"
      assert html =~ "Date"
      assert html =~ "Notes"
      refute html =~ "Edit"
      refute html =~ "Delete"
    end
  end

  describe "show_total_expenses component" do
    test "renders total expenses display" do
      assigns = %{total_expenses: "150.50"}

      html =
        assigns
        |> ExpenseComponents.show_total_expenses()
        |> rendered_to_string()

      assert html =~ "Total Expenses"
      assert html =~ "150.50"
    end

    test "renders with zero total" do
      assigns = %{total_expenses: "0"}

      html =
        assigns
        |> ExpenseComponents.show_total_expenses()
        |> rendered_to_string()

      assert html =~ "Total Expenses"
      assert html =~ "0"
    end
  end

  describe "show_total_budget component" do
    test "renders budget information" do
      category = %{
        "monthly_budget" => 500,
        "total_spent" => 200
      }

      assigns = %{category: category}

      html =
        assigns
        |> ExpenseComponents.show_total_budget()
        |> rendered_to_string()

      assert html =~ "Monthly Budget"
      assert html =~ "$500"
      assert html =~ "Total spent"
      assert html =~ "200"
      assert html =~ "Remaining"
      assert html =~ "300"
    end

    test "renders when over budget" do
      category = %{
        "monthly_budget" => 500,
        "total_spent" => 600
      }

      assigns = %{category: category}

      html =
        assigns
        |> ExpenseComponents.show_total_budget()
        |> rendered_to_string()

      assert html =~ "Monthly Budget"
      assert html =~ "$500"
      assert html =~ "Total spent"
      assert html =~ "600"
      assert html =~ "Remaining"
      assert html =~ "-100"
    end
  end

  describe "dropdown component" do
    setup do
      categories = [
        %{id: "1", name: "Groceries", monthly_budget: 500, total_spent: 200},
        %{id: "2", name: "Transport", monthly_budget: 300, total_spent: 150}
      ]

      %{categories: categories}
    end

    test "renders dropdown with categories", %{categories: categories} do
      assigns = %{category_list: categories, selected: nil}

      html =
        assigns
        |> ExpenseComponents.dropdown()
        |> rendered_to_string()

      assert html =~ "Select category"
      assert html =~ "Groceries"
      assert html =~ "Transport"
    end

    test "renders dropdown with selected category", %{categories: categories} do
      assigns = %{category_list: categories, selected: "Groceries"}

      html =
        assigns
        |> ExpenseComponents.dropdown()
        |> rendered_to_string()

      assert html =~ "Groceries"
      assert html =~ "Transport"
    end
  end
end
