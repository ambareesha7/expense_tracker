defmodule ExpenseTracker.Categories do
  @moduledoc """
  The Categories context.
  """

  import Ecto.Query, warn: false
  alias ExpenseTracker.Repo
  require Logger
  alias ExpenseTracker.Categories.Category

  @doc """
  Returns the list of categories.

  ## Examples

      iex> list_categories()
      [%Category{}, ...]

  """
  def list_categories do
    Repo.all(Category)
  end

  def list_categories_with_expenses do
    Repo.all(Category)
    |> Repo.preload(:expenses)
  end

  @doc """
  Gets a single category.

  Raises `Ecto.NoResultsError` if the Category does not exist.

  ## Examples

      iex> get_category!(123)
      %Category{}

      iex> get_category!(456)
      ** (Ecto.NoResultsError)

  """
  def get_category!(id), do: Repo.get!(Category, id)

  def get_category_with_expenses!(id) do
    Repo.get!(Category, id)
    |> Repo.preload(:expenses)
  end

  def get_categories_with_total_spent do
    list_categories_with_expenses()
    |> Enum.map(fn category ->
      total_spent =
        category.expenses
        |> Enum.reduce(Decimal.new(0), fn expense, acc ->
          case expense.amount do
            %{"amount" => amount} when is_number(amount) ->
              Decimal.add(acc, Decimal.new(amount))

            %{"amount" => amount} when is_binary(amount) ->
              Decimal.add(acc, Decimal.new(amount))

            _ ->
              acc
          end
        end)

      Map.put(category, :total_spent, Decimal.to_float(total_spent))
    end)
  end

  @doc """
  Creates a category.

  ## Examples

      iex> create_category(%{field: value})
      {:ok, %Category{}}

      iex> create_category(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_category(attrs) do
    %Category{}
    |> Category.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a category.

  ## Examples

      iex> update_category(category, %{field: new_value})
      {:ok, %Category{}}

      iex> update_category(category, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_category(%Category{} = category, attrs) do
    category
    |> Category.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a category.

  ## Examples

      iex> delete_category(category)
      {:ok, %Category{}}

      iex> delete_category(category)
      {:error, %Ecto.Changeset{}}

  """
  def delete_category(%Category{} = category) do
    Repo.delete(category)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking category changes.

  ## Examples

      iex> change_category(category)
      %Ecto.Changeset{data: %Category{}}

  """
  def change_category(%Category{} = category, attrs \\ %{}) do
    Category.changeset(category, attrs)
  end
end
