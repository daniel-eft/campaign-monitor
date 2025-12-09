defmodule CampaignMonitor.Campaigns.Campaign do
  @moduledoc """
  Schema for Campaign.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "campaigns" do
    field(:name, :string)
    field(:daily_budget, :decimal)
    field(:status, Ecto.Enum, values: [:active, :paused], default: :paused)

    has_many(:events, CampaignMonitor.Campaigns.Event)

    timestamps()
  end

  @doc false
  def changeset(campaign, attrs) do
    campaign
    |> cast(attrs, [:name, :daily_budget, :status])
    |> validate_required([:name, :daily_budget, :status])
    |> validate_number(:daily_budget, greater_than: 0)
    |> validate_number(:daily_budget, greater_than: 0)
  end
end
