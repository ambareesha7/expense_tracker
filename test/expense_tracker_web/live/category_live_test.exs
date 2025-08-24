defmodule ExpenseTrackerWeb.CategoryLiveTest do
  use ExpenseTrackerWeb.ConnCase

  import Phoenix.LiveViewTest
  import ExpenseTracker.CategoriesFixtures

  @create_attrs %{name: "some name", description: "some description", monthly_budget: 42}
  @update_attrs %{
    name: "some updated name",
    description: "some updated description",
    monthly_budget: 43
  }
  @invalid_attrs %{name: nil, description: nil, monthly_budget: nil}

  defp create_category(_) do
    category = category_fixture()
    %{category: category}
  end

  describe "Index" do
    setup [:create_category]

    test "lists all categories", %{conn: conn, category: category} do
      {:ok, _index_live, html} = live(conn, ~p"/categories")

      assert html =~ "List of Categories"
      assert html =~ category.name
    end

    test "saves new category", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/categories")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Category")
               |> render_click()
               |> follow_redirect(conn, ~p"/categories/new")

      assert render(form_live) =~ "New Category"

      assert form_live
             |> form("#category-form", category: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#category-form", category: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/categories")

      html = render(index_live)
      assert html =~ "Category created successfully"
      assert html =~ "some name"
    end
  end

  describe "Show" do
    setup [:create_category]

    test "displays category", %{conn: conn, category: category} do
      {:ok, _show_live, html} = live(conn, ~p"/categories/#{category}")

      assert html =~ "Show Category"
      assert html =~ category.name
    end

    test "updates category and returns to show", %{conn: conn, category: category} do
      {:ok, show_live, _html} = live(conn, ~p"/categories/#{category}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/categories/#{category}/edit?return_to=show")

      assert render(form_live) =~ "Edit Category"

      assert form_live
             |> form("#category-form", category: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#category-form", category: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/categories/#{category}")

      html = render(show_live)
      assert html =~ "Category updated successfully"
      assert html =~ "some updated name"
    end
  end

  describe "Form - New" do
    test "renders new category form", %{conn: conn} do
      {:ok, form_live, html} = live(conn, ~p"/categories/new")

      assert html =~ "New Category"
      assert html =~ "Use this form to manage category records"
      assert has_element?(form_live, "#category-form")
    end

    test "validates required fields on new category form", %{conn: conn} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/new")

      assert form_live
             |> form("#category-form", category: %{name: "", monthly_budget: ""})
             |> render_change() =~ "can&#39;t be blank"
    end

    test "validates field lengths on new category form", %{conn: conn} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/new")

      # Test name too short
      assert form_live
             |> form("#category-form", category: %{name: "A", monthly_budget: 100})
             |> render_change() =~ "should be at least 2 character"

      # Test name too long
      long_name = String.duplicate("A", 101)

      assert form_live
             |> form("#category-form", category: %{name: long_name, monthly_budget: 100})
             |> render_change() =~ "should be at most 100 character"

      # Test description too short when provided
      assert form_live
             |> form("#category-form",
               category: %{name: "Valid Name", description: "A", monthly_budget: 100}
             )
             |> render_change() =~ "should be at least 2 character"
    end

    test "saves new category with valid data", %{conn: conn} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/new")

      category_attrs = %{
        name: "Test Category",
        description: "Test Description",
        monthly_budget: 300
      }

      assert {:ok, index_live, _html} =
               form_live
               |> form("#category-form", category: category_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/categories")

      html = render(index_live)
      assert html =~ "Category created successfully"
      assert html =~ "Test Category"
    end

    test "handles cancel button on new category form", %{conn: conn} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/new")

      assert {:ok, index_live, _html} =
               form_live
               |> element("a", "Cancel")
               |> render_click()
               |> follow_redirect(conn, ~p"/categories")

      assert render(index_live) =~ "List of Categories"
    end
  end

  describe "Form - Edit" do
    setup [:create_category]

    test "renders edit category form", %{conn: conn, category: category} do
      {:ok, form_live, html} = live(conn, ~p"/categories/#{category}/edit")

      assert html =~ "Edit Category"
      assert html =~ "Use this form to manage category records"
      assert has_element?(form_live, "#category-form")

      # Check that form is pre-populated
      assert html =~ category.name
      assert html =~ category.description
      assert html =~ to_string(category.monthly_budget)
    end

    test "validates required fields on edit category form", %{conn: conn, category: category} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/#{category}/edit")

      assert form_live
             |> form("#category-form", category: %{name: "", monthly_budget: ""})
             |> render_change() =~ "can&#39;t be blank"
    end

    test "updates category with valid data", %{conn: conn, category: category} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/#{category}/edit")

      update_attrs = %{
        name: "Updated Category Name",
        description: "Updated description",
        monthly_budget: 450
      }

      assert {:ok, index_live, _html} =
               form_live
               |> form("#category-form", category: update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/categories")

      html = render(index_live)
      assert html =~ "Category updated successfully"
      assert html =~ "Updated Category Name"
    end

    test "updates category and returns to show when return_to=show", %{
      conn: conn,
      category: category
    } do
      {:ok, form_live, _html} = live(conn, ~p"/categories/#{category}/edit?return_to=show")

      update_attrs = %{
        name: "Updated Show Category",
        description: "Updated for show",
        monthly_budget: 600
      }

      assert {:ok, show_live, _html} =
               form_live
               |> form("#category-form", category: update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/categories/#{category}")

      html = render(show_live)
      assert html =~ "Category updated successfully"
      assert html =~ "Updated Show Category"
    end

    test "handles cancel button on edit category form", %{conn: conn, category: category} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/#{category}/edit")

      assert {:ok, index_live, _html} =
               form_live
               |> element("a", "Cancel")
               |> render_click()
               |> follow_redirect(conn, ~p"/categories")

      assert render(index_live) =~ "List of Categories"
    end

    test "handles cancel with return_to=show", %{conn: conn, category: category} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/#{category}/edit?return_to=show")

      assert {:ok, show_live, _html} =
               form_live
               |> element("a", "Cancel")
               |> render_click()
               |> follow_redirect(conn, ~p"/categories/#{category}")

      assert render(show_live) =~ "Category"
    end

    test "shows validation errors for invalid data", %{conn: conn, category: category} do
      {:ok, form_live, _html} = live(conn, ~p"/categories/#{category}/edit")

      assert form_live
             |> form("#category-form",
               category: %{name: "A", description: "B", monthly_budget: "invalid"}
             )
             |> render_change() =~ "should be at least 2 character"
    end
  end

  describe "Show Page" do
    setup [:create_category]

    test "displays category details", %{conn: conn, category: category} do
      {:ok, _show_live, html} = live(conn, ~p"/categories/#{category}")

      assert html =~ "Show Category"
      assert html =~ category.id
      assert html =~ category.name
      assert html =~ category.description
      assert html =~ to_string(category.monthly_budget)
    end

    test "has edit button that navigates to edit form", %{conn: conn, category: category} do
      {:ok, show_live, _html} = live(conn, ~p"/categories/#{category}")

      assert {:ok, form_live, _html} =
               show_live
               |> element("a", "Edit category")
               |> render_click()
               |> follow_redirect(conn, ~p"/categories/#{category}/edit?return_to=show")

      assert render(form_live) =~ "Edit Category"
    end

    test "has back button that navigates to categories index", %{conn: conn, category: category} do
      {:ok, show_live, _html} = live(conn, ~p"/categories/#{category}")

      assert {:ok, index_live, _html} =
               show_live
               |> element("a[href='/categories']")
               |> render_click()
               |> follow_redirect(conn, ~p"/categories")

      assert render(index_live) =~ "List of Categories"
    end
  end
end
