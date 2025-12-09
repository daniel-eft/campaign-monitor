defmodule CampaignMonitor.Repo.Migrations.CreateEvents do
  use Ecto.Migration

  def change do
    create table(:events) do
      add :campaign_id, references(:campaigns, on_delete: :delete_all), null: false
      add :event_type, :string, null: false
      add :timestamp, :utc_datetime, null: false

      timestamps()
    end

    create index(:events, [:campaign_id])
    create index(:events, [:event_type])
    create index(:events, [:timestamp])
  end
end
