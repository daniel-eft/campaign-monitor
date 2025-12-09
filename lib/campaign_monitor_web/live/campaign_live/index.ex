defmodule CampaignMonitorWeb.CampaignLive.Index do
  use CampaignMonitorWeb, :live_view

  alias CampaignMonitor.Campaigns
  alias CampaignMonitor.Campaigns.Campaign
  require Logger

  @impl true
  def mount(_params, _session, socket) do
    campaigns = Campaigns.list_campaigns()

    {:ok,
     socket
     |> stream(:campaigns, campaigns)
     |> assign(:has_campaigns, length(campaigns) > 0)}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    Logger.info("Editing campaign #{id}")

    socket
    |> assign(:page_title, "Edit Campaign")
    |> assign(:campaign, Campaigns.get_campaign!(id))
  end

  defp apply_action(socket, :new, _params) do
    Logger.info("Creating new campaign")

    socket
    |> assign(:page_title, "New Campaign")
    |> assign(:campaign, %Campaign{})
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Campaigns")
    |> assign(:campaign, nil)
  end

  @impl true
  def handle_info({CampaignMonitorWeb.CampaignLive.FormComponent, {:saved, campaign}}, socket) do
    {:noreply,
     socket
     |> stream_insert(:campaigns, campaign)
     |> assign(:has_campaigns, true)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    campaign = Campaigns.get_campaign!(id)
    {:ok, _} = Campaigns.delete_campaign(campaign)

    # Check if there are any campaigns left
    campaigns_count = length(Campaigns.list_campaigns())

    {:noreply,
     socket
     |> stream_delete(:campaigns, campaign)
     |> assign(:has_campaigns, campaigns_count > 0)}
  end
end
