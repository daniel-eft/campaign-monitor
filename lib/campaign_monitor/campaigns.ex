defmodule CampaignMonitor.Campaigns do
  @moduledoc """
  The Campaigns context.
  """

  import Ecto.Query, warn: false
  alias CampaignMonitor.Repo

  alias CampaignMonitor.Campaigns.Campaign
  alias CampaignMonitor.Campaigns.Event

  @doc """
  Returns the list of campaigns.
  """
  def list_campaigns do
    Repo.all(Campaign)
  end

  @doc """
  Gets a single campaign.

  Raises `Ecto.NoResultsError` if the Campaign does not exist.
  """
  def get_campaign!(id), do: Repo.get!(Campaign, id)

  @doc """
  Creates a campaign.
  """
  def create_campaign(attrs \\ %{}) do
    %Campaign{}
    |> Campaign.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a campaign.
  """
  def update_campaign(%Campaign{} = campaign, attrs) do
    campaign
    |> Campaign.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a campaign.
  """
  def delete_campaign(%Campaign{} = campaign) do
    # Stop the simulator if it's running to prevent zombie processes
    CampaignMonitor.SimulatorSupervisor.stop_simulator(campaign.id)
    Repo.delete(campaign)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking campaign changes.
  """
  def change_campaign(%Campaign{} = campaign, attrs \\ %{}) do
    Campaign.changeset(campaign, attrs)
  end

  @doc """
  Creates an event for a campaign.
  """
  def create_event(attrs \\ %{}) do
    %Event{}
    |> Event.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Returns the list of events for a campaign.
  """
  def list_events(campaign_id) do
    Event
    |> where([e], e.campaign_id == ^campaign_id)
    |> order_by([e], desc: e.timestamp)
    |> limit(50)
    |> Repo.all()
  end

  @doc """
  Returns campaign metrics (impressions, clicks, CTR).
  """
  def get_campaign_metrics(campaign_id) do
    impressions =
      Event
      |> where([e], e.campaign_id == ^campaign_id and e.event_type == "impression")
      |> Repo.aggregate(:count, :id) || 0

    clicks =
      Event
      |> where([e], e.campaign_id == ^campaign_id and e.event_type == "click")
      |> Repo.aggregate(:count, :id) || 0

    ctr = if impressions > 0, do: Float.round(clicks / impressions * 100, 2), else: 0.0

    %{
      impressions: impressions,
      clicks: clicks,
      ctr: ctr
    }
  end
end
