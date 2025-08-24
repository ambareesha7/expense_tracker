defmodule ExpenseTracker.Repo.Migrations.CreateExpenses do
  use Ecto.Migration

  def change do
    create table(:expenses, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :description, :string, null: false
      add :amount, :map, null: false
      add :date, :naive_datetime, null: false
      add :notes, :string
      add :category_id, references(:categories, on_delete: :delete_all, type: :binary_id)

      timestamps(type: :utc_datetime)
    end

    create index(:expenses, [:category_id])
  end
end
