defmodule ExpenseTracker.Categories.Category do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "categories" do
    field :name, :string
    field :description, :string
    field :monthly_budget, :integer
    field :total_spent, :decimal, virtual: true
    has_many :expenses, ExpenseTracker.Expenses.Expense

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(category, attrs) do
    category
    |> cast(attrs, [:name, :description, :monthly_budget])
    |> validate_required([:name, :monthly_budget])
    |> validate_length(:name, min: 2, max: 100)
    |> validate_length(:description, min: 2, max: 255)
    |> unique_constraint(:name)
  end
end
