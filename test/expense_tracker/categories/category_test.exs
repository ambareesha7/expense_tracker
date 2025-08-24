defmodule ExpenseTracker.Categories.CategoryTest do
  use ExpenseTracker.DataCase

  alias ExpenseTracker.Categories.Category

  describe "changeset/2" do
    test "with valid data" do
      attrs = %{
        name: "Groceries",
        description: "Food and household items",
        monthly_budget: 500
      }

      changeset = Category.changeset(%Category{}, attrs)

      assert changeset.valid?
      assert changeset.changes.name == "Groceries"
      assert changeset.changes.description == "Food and household items"
      assert changeset.changes.monthly_budget == 500
    end

    test "with invalid data returns error changeset" do
      changeset = Category.changeset(%Category{}, %{})

      refute changeset.valid?
      assert %{name: ["can't be blank"]} = errors_on(changeset)
      assert %{monthly_budget: ["can't be blank"]} = errors_on(changeset)
    end

    test "validates required fields" do
      changeset = Category.changeset(%Category{}, %{description: "test"})

      refute changeset.valid?
      assert %{name: ["can't be blank"]} = errors_on(changeset)
      assert %{monthly_budget: ["can't be blank"]} = errors_on(changeset)
    end

    test "validates name length minimum" do
      changeset =
        Category.changeset(%Category{}, %{
          name: "A",
          monthly_budget: 100
        })

      refute changeset.valid?
      assert %{name: ["should be at least 2 character(s)"]} = errors_on(changeset)
    end

    test "validates name length maximum" do
      long_name = String.duplicate("A", 101)

      changeset =
        Category.changeset(%Category{}, %{
          name: long_name,
          monthly_budget: 100
        })

      refute changeset.valid?
      assert %{name: ["should be at most 100 character(s)"]} = errors_on(changeset)
    end

    test "validates description length minimum when provided" do
      changeset =
        Category.changeset(%Category{}, %{
          name: "Valid Name",
          description: "A",
          monthly_budget: 100
        })

      refute changeset.valid?
      assert %{description: ["should be at least 2 character(s)"]} = errors_on(changeset)
    end

    test "validates description length maximum" do
      long_description = String.duplicate("A", 256)

      changeset =
        Category.changeset(%Category{}, %{
          name: "Valid Name",
          description: long_description,
          monthly_budget: 100
        })

      refute changeset.valid?
      assert %{description: ["should be at most 255 character(s)"]} = errors_on(changeset)
    end

    test "allows nil description" do
      changeset =
        Category.changeset(%Category{}, %{
          name: "Valid Name",
          monthly_budget: 100
        })

      assert changeset.valid?
      refute Map.has_key?(changeset.changes, :description)
    end

    test "validates unique name constraint would be enforced in database" do
      # This tests that the constraint is set up, but we can't easily test
      # the actual database constraint in a unit test without inserting data
      changeset =
        Category.changeset(%Category{}, %{
          name: "Unique Name",
          monthly_budget: 100
        })

      assert changeset.valid?
      # The unique_constraint/2 call is set up in the changeset
      assert changeset.constraints != []
      assert Enum.any?(changeset.constraints, &(&1.type == :unique))
    end

    test "casts all allowed fields" do
      attrs = %{
        "name" => "Test Category",
        "description" => "Test Description",
        "monthly_budget" => "500",
        # virtual field, should not be cast
        "total_spent" => "100.50",
        "invalid_field" => "should be ignored"
      }

      changeset = Category.changeset(%Category{}, attrs)

      assert changeset.changes.name == "Test Category"
      assert changeset.changes.description == "Test Description"
      assert changeset.changes.monthly_budget == 500
      refute Map.has_key?(changeset.changes, :total_spent)
      refute Map.has_key?(changeset.changes, :invalid_field)
    end

    test "handles string inputs for monthly_budget" do
      changeset =
        Category.changeset(%Category{}, %{
          name: "Test Category",
          monthly_budget: "250"
        })

      assert changeset.valid?
      assert changeset.changes.monthly_budget == 250
    end

    test "handles integer inputs for monthly_budget" do
      changeset =
        Category.changeset(%Category{}, %{
          name: "Test Category",
          monthly_budget: 250
        })

      assert changeset.valid?
      assert changeset.changes.monthly_budget == 250
    end
  end
end
