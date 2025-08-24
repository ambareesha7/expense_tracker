defmodule ExpenseTracker.Expenses.Expense do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "expenses" do
    field :description, :string
    field :amount, :map
    field :date, :naive_datetime
    field :notes, :string
    belongs_to :category, ExpenseTracker.Categories.Category

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(expense, attrs) do
    expense
    |> cast(attrs, [:description, :amount, :date, :notes, :category_id])
    |> validate_required([:description, :date, :amount, :category_id])

    # |> validate_money(:amount)
  end
end
