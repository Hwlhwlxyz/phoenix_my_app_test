defmodule MyApp.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :name, :string
      add :note, :string

      timestamps(type: :utc_datetime)
    end
  end
end
