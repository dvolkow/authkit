defmodule AuthKit.Repo.Migrations.CreateSessions do
  use Ecto.Migration

  def change do
    create table(:sessions) do
      add(:user_id, :int, null: false)
      add(:token, :string, null: false)
      add(:exp_at, :utc_datetime)

      timestamps()
    end

    create(unique_index(:sessions, [:token]))
  end
end
