defmodule ExpenseTrackerWeb.RouterIntegrationTest do
  use ExpenseTrackerWeb.ConnCase

  import ExpenseTracker.CategoriesFixtures
  import ExpenseTracker.ExpensesFixtures

  describe "root path" do
    test "GET / renders home page", %{conn: conn} do
      conn = get(conn, ~p"/")
      assert html_response(conn, 200) =~ "Build Expenses Tracker"
    end
  end

  describe "category routes" do
    setup do
      category = category_fixture()
      %{category: category}
    end

    test "GET /categories renders categories index", %{conn: conn} do
      conn = get(conn, ~p"/categories")
      assert html_response(conn, 200) =~ "List of Categories"
    end

    test "GET /categories/new renders new category form", %{conn: conn} do
      conn = get(conn, ~p"/categories/new")
      assert html_response(conn, 200) =~ "New Category"
    end

    test "GET /categories/:id renders category show", %{conn: conn, category: category} do
      conn = get(conn, ~p"/categories/#{category}")
      assert html_response(conn, 200) =~ "Show Category"
      assert html_response(conn, 200) =~ category.name
    end

    test "GET /categories/:id/edit renders edit category form", %{conn: conn, category: category} do
      conn = get(conn, ~p"/categories/#{category}/edit")
      assert html_response(conn, 200) =~ "Edit Category"
    end
  end

  describe "expense routes" do
    setup do
      expense = expense_fixture()
      %{expense: expense}
    end

    test "GET /expenses renders expenses index", %{conn: conn} do
      conn = get(conn, ~p"/expenses")
      assert html_response(conn, 200) =~ "List of Expenses"
    end

    test "GET /expenses/new renders new expense form", %{conn: conn} do
      conn = get(conn, ~p"/expenses/new")
      assert html_response(conn, 200) =~ "New Expense"
    end

    test "GET /expenses/:id renders expense show", %{conn: conn, expense: expense} do
      conn = get(conn, ~p"/expenses/#{expense}")
      assert html_response(conn, 200) =~ "Show Expense"
      assert html_response(conn, 200) =~ expense.description
    end

    test "GET /expenses/:id/edit renders edit expense form", %{conn: conn, expense: expense} do
      conn = get(conn, ~p"/expenses/#{expense}/edit")
      assert html_response(conn, 200) =~ "Edit Expense"
    end
  end

  describe "navigation flow" do
    setup do
      category = category_fixture()
      expense = expense_fixture()
      %{category: category, expense: expense}
    end

    test "can navigate from home to categories", %{conn: conn} do
      # Start at home page
      conn = get(conn, ~p"/")
      assert html_response(conn, 200) =~ "See categories"

      # Navigate to categories
      conn = get(conn, ~p"/categories")
      assert html_response(conn, 200) =~ "List of Categories"
    end

    test "can navigate between categories and expenses", %{conn: conn, category: category} do
      # Start at categories index
      conn = get(conn, ~p"/categories")
      assert html_response(conn, 200) =~ "View expenses"

      # Navigate to expenses
      conn = get(conn, ~p"/expenses")
      assert html_response(conn, 200) =~ "List of Expenses"

      # Navigate to category show from expenses (via back button concept)
      conn = get(conn, ~p"/categories/#{category}")
      assert html_response(conn, 200) =~ "Show Category"
    end

    test "can navigate through CRUD operations for categories", %{conn: conn, category: category} do
      # Index
      conn = get(conn, ~p"/categories")
      assert html_response(conn, 200) =~ "List of Categories"

      # New
      conn = get(conn, ~p"/categories/new")
      assert html_response(conn, 200) =~ "New Category"

      # Show
      conn = get(conn, ~p"/categories/#{category}")
      assert html_response(conn, 200) =~ "Show Category"

      # Edit
      conn = get(conn, ~p"/categories/#{category}/edit")
      assert html_response(conn, 200) =~ "Edit Category"
    end

    test "can navigate through CRUD operations for expenses", %{conn: conn, expense: expense} do
      # Index
      conn = get(conn, ~p"/expenses")
      assert html_response(conn, 200) =~ "List of Expenses"

      # New
      conn = get(conn, ~p"/expenses/new")
      assert html_response(conn, 200) =~ "New Expense"

      # Show
      conn = get(conn, ~p"/expenses/#{expense}")
      assert html_response(conn, 200) =~ "Show Expense"

      # Edit
      conn = get(conn, ~p"/expenses/#{expense}/edit")
      assert html_response(conn, 200) =~ "Edit Expense"
    end
  end

  describe "route parameters" do
    setup do
      category = category_fixture()
      expense = expense_fixture()
      %{category: category, expense: expense}
    end

    test "handles return_to parameter for category edit", %{conn: conn, category: category} do
      conn = get(conn, ~p"/categories/#{category}/edit?return_to=show")
      assert html_response(conn, 200) =~ "Edit Category"
    end

    test "handles return_to parameter for expense edit", %{conn: conn, expense: expense} do
      conn = get(conn, ~p"/expenses/#{expense}/edit?return_to=show")
      assert html_response(conn, 200) =~ "Edit Expense"
    end

    test "handles invalid category ID", %{conn: conn} do
      invalid_id = "00000000-0000-0000-0000-000000000000"

      assert_raise Ecto.NoResultsError, fn ->
        get(conn, ~p"/categories/#{invalid_id}")
      end
    end

    test "handles invalid expense ID", %{conn: conn} do
      invalid_id = "00000000-0000-0000-0000-000000000000"

      assert_raise Ecto.NoResultsError, fn ->
        get(conn, ~p"/expenses/#{invalid_id}")
      end
    end
  end

  describe "response headers and content types" do
    test "returns HTML content type for all routes", %{conn: conn} do
      routes = [
        ~p"/",
        ~p"/categories",
        ~p"/categories/new",
        ~p"/expenses",
        ~p"/expenses/new"
      ]

      for route <- routes do
        conn = get(conn, route)
        assert get_resp_header(conn, "content-type") |> List.first() =~ "text/html"
      end
    end

    test "includes security headers", %{conn: conn} do
      conn = get(conn, ~p"/")

      # Check for content security policy or other security headers
      # CSRF token is in the HTML meta tag, not response header
      assert get_resp_header(conn, "x-frame-options") != [] ||
               get_resp_header(conn, "x-content-type-options") != []
    end
  end

  describe "error handling" do
    test "handles non-existent routes", %{conn: conn} do
      conn = get(conn, "/non-existent-route")
      assert html_response(conn, 404)
    end

    test "handles invalid UUID format in routes", %{conn: conn} do
      # Invalid UUIDs cause Ecto.Query.CastError, not NoRouteError
      assert_raise Ecto.Query.CastError, fn ->
        get(conn, "/categories/invalid-uuid")
      end

      assert_raise Ecto.Query.CastError, fn ->
        get(conn, "/expenses/invalid-uuid")
      end
    end
  end
end
