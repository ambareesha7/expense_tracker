defmodule ExpenseTracker.Expenses.Expense do
  require Decimal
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

    # embeds_one :amount, UserMoney do
    #   field :amount, :decimal
    #   field :currency, :string
    # end

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(expense, attrs) do
    expense
    |> cast(attrs, [:description, :date, :amount, :notes, :category_id])
    |> validate_required([:description, :date, :amount, :category_id])
    |> foreign_key_constraint(:category_id)

    # |> validate_money(:amount)

    # |> cast_embed(:amount, required: true)
  end

  def validate_money(changeset, field) when is_map_key(field, "amount") do
    validate_change(changeset, :amount, fn :amount, value ->
      if Regex.match?(~r/^\d+(\.\d+)?$/, to_string(value["amount"])) do
        [{:amount, "amount must be a number"}]
      else
        []
      end
    end)
  end

  def validate_money(changeset, field) when is_map(field) do
    validate_change(changeset, :amount, fn :amount, _value ->
      [{:amount, "amount can't be blank"}]
    end)
  end

  def validate_money(changeset, field) when not is_map(field) do
    validate_change(changeset, :amount, fn :amount, _value ->
      [{:amount, "amount field must be a map with %{amount: number, currency: string}"}]
    end)
  end
end

# defmodule UserMoney do
#   use Ecto.Schema
#   import Ecto.Changeset

#   embedded_schema do
#     field :amount, :decimal
#     field :currency, :string
#   end

#   def changeset(user_money, attrs) do
#     user_money
#     |> cast(attrs, [:amount, :currency])
#     |> validate_required([:amount, :currency])
#   end
# end
