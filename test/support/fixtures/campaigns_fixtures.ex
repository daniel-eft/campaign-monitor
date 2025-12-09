defmodule CampaignMonitor.CampaignsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `CampaignMonitor.Campaigns` context.
  """

  @doc """
  Generate a campaign.
  """
  def campaign_fixture(attrs \\ %{}) do
    {:ok, campaign} =
      attrs
      |> Enum.into(%{
        name: "Test Campaign #{System.unique_integer([:positive])}",
        daily_budget: "100.00",
        status: :active
      })
      |> CampaignMonitor.Campaigns.create_campaign()

    campaign
  end

  @doc """
  Generate an event.
  """
  def event_fixture(campaign_id, event_type \\ "impression") do
    {:ok, event} =
      %{
        campaign_id: campaign_id,
        event_type: event_type,
        timestamp: DateTime.utc_now()
      }
      |> CampaignMonitor.Campaigns.create_event()

    event
  end
end
