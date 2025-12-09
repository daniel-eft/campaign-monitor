defmodule CampaignMonitor.Campaigns.Event do
  @moduledoc """
  Schema for Event.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "events" do
    field(:event_type, :string)
    field(:timestamp, :utc_datetime)

    belongs_to(:campaign, CampaignMonitor.Campaigns.Campaign)

    timestamps()
  end

  @doc false
  def changeset(event, attrs) do
    event
    |> cast(attrs, [:campaign_id, :event_type, :timestamp])
    |> validate_required([:campaign_id, :event_type, :timestamp])
    |> validate_inclusion(:event_type, ["impression", "click"])
    |> foreign_key_constraint(:campaign_id)
  end
end
