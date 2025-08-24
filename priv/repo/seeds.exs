# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     ExpenseTracker.Repo.insert!(%ExpenseTracker.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.
# Seed Categories
require Logger
alias ExpenseTracker.Categories
alias ExpenseTracker.Categories.Category
alias ExpenseTracker.Expenses.Expense

categories = [
  %{
    name: "Food & Dining",
    description: "Groceries, restaurants, and dining out",
    monthly_budget: 5000
  },
  %{
    name: "Transportation",
    description: "Gas, public transport, and vehicle expenses",
    monthly_budget: 3000
  },
  %{
    name: "Entertainment",
    description: "Movies, games, and recreational activities",
    monthly_budget: 2000
  },
  %{
    name: "Utilities",
    description: "Electricity, water, internet, and phone bills",
    monthly_budget: 2500
  },
  %{
    name: "Healthcare",
    description: "Medical expenses, prescriptions, and insurance",
    monthly_budget: 1500
  }
]

inserted_categories =
  Enum.map(categories, fn category_attrs ->
    {:ok, inserted_category} =
      ExpenseTracker.Repo.insert(
        %Category{
          name: category_attrs.name,
          description: category_attrs.description,
          monthly_budget: category_attrs.monthly_budget
        },
        on_conflict: :nothing,
        # on_conflict: {:replace_all_except, fields_not_to_be_updated},
        #     conflict_target: [:product, :version],
        # conflict_target: [:name, :id],
        returning: true
      )

    inserted_category
  end)

# Logger.warning(category_insert: inserted_categories)
categories = Categories.list_categories()

# Seed Expenses for each category
expense_templates = [
  %{description: "Grocery shopping", note: "Weekly grocery run"},
  %{description: "Coffee shop", note: "Morning coffee"},
  %{description: "Lunch", note: "Lunch break meal"},
  %{description: "Dinner out", note: "Restaurant dinner"},
  %{description: "Snacks", note: "Afternoon snacks"},
  %{description: "Breakfast", note: "Morning meal"},
  %{description: "Food delivery", note: "Delivered meal"},
  %{description: "Beverages", note: "Drinks and beverages"},
  %{description: "Specialty items", note: "Special food items"},
  %{description: "Bulk purchase", note: "Large quantity purchase"}
]

Enum.each(categories, fn category ->
  Logger.warning(category_insideee: category)

  Enum.each(expense_templates, fn expense_template ->
    # Generate random amounts between $5-$200
    random_amount = Enum.random(5..200)

    ExpenseTracker.Repo.insert(
      %Expense{
        description: expense_template.description,
        notes: expense_template.note,
        amount: %{amount: Decimal.to_string(Decimal.new(random_amount)), currency: :USD},
        date:
          NaiveDateTime.add(
            NaiveDateTime.utc_now(:second, Calendar.ISO),
            -Enum.random(0..365),
            :day
          ),
        category_id: category.id
      },
      on_conflict: :nothing,
      # conflict_target: [:category_id],
      returning: true
      # conflict_target: [:description, :date, :category_id]
    )
  end)
end)
