defmodule CampaignMonitor.Repo.Migrations.CreateCampaigns do
  use Ecto.Migration

  def change do
    create table(:campaigns) do
      add :name, :string, null: false
      add :daily_budget, :decimal, precision: 10, scale: 2, null: false
      add :status, :string, null: false, default: "paused"

      timestamps()
    end

    create index(:campaigns, [:status])
  end
end
