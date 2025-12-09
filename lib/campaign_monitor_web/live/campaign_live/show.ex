defmodule CampaignMonitorWeb.CampaignLive.Show do
  use CampaignMonitorWeb, :live_view

  alias CampaignMonitor.Campaigns
  alias CampaignMonitor.SimulatorSupervisor
  alias CampaignMonitor.TrafficSimulator
  alias Phoenix.PubSub

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(%{"id" => id}, _, socket) do
    campaign = Campaigns.get_campaign!(id)

    # Subscribe to campaign events
    PubSub.subscribe(CampaignMonitor.PubSub, "campaign:#{id}")

    # Load initial events and metrics
    events = Campaigns.list_events(id)
    metrics = Campaigns.get_campaign_metrics(id)
    simulator_status = TrafficSimulator.get_status(id)

    {:noreply,
     socket
     |> assign(:page_title, "Campaign: #{campaign.name}")
     |> assign(:campaign, campaign)
     |> assign(:events, events)
     |> assign(:metrics, metrics)
     |> assign(:simulator_running, simulator_status == :running)}
  end

  @impl true
  def handle_info({:new_event, event}, socket) do
    # Update state in memory to avoid DB hits
    updated_events = [event | socket.assigns.events] |> Enum.take(50)

    current_metrics = socket.assigns.metrics

    updated_metrics =
      case event.event_type do
        "impression" ->
          new_imps = current_metrics.impressions + 1

          %{
            current_metrics
            | impressions: new_imps,
              ctr: calculate_ctr(current_metrics.clicks, new_imps)
          }

        "click" ->
          new_clicks = current_metrics.clicks + 1

          %{
            current_metrics
            | clicks: new_clicks,
              ctr: calculate_ctr(new_clicks, current_metrics.impressions)
          }

        _ ->
          current_metrics
      end

    {:noreply,
     socket
     |> assign(:events, updated_events)
     |> assign(:metrics, updated_metrics)}
  end

  defp calculate_ctr(clicks, impressions) when impressions > 0 do
    Float.round(clicks / impressions * 100, 2)
  end

  defp calculate_ctr(_clicks, _impressions), do: 0.0

  @impl true
  def handle_event("start_simulation", _params, socket) do
    campaign = socket.assigns.campaign

    # Validate campaign status before starting simulation
    if campaign.status != :active do
      {:noreply,
       socket
       |> put_flash(
         :error,
         "Cannot start simulation on a paused campaign. Please activate the campaign first."
       )}
    else
      campaign_id = campaign.id

      case SimulatorSupervisor.start_simulator(campaign_id) do
        {:ok, _pid} ->
          {:noreply,
           socket
           |> assign(:simulator_running, true)
           |> put_flash(:info, "Traffic simulation started")}

        {:error, {:already_started, _pid}} ->
          {:noreply,
           socket
           |> assign(:simulator_running, true)
           |> put_flash(:info, "Traffic simulation already running")}

        {:error, reason} ->
          {:noreply,
           socket
           |> put_flash(:error, "Failed to start simulation: #{inspect(reason)}")}
      end
    end
  end

  @impl true
  def handle_event("stop_simulation", _params, socket) do
    campaign_id = socket.assigns.campaign.id
    SimulatorSupervisor.stop_simulator(campaign_id)

    {:noreply,
     socket
     |> assign(:simulator_running, false)
     |> put_flash(:info, "Traffic simulation stopped")}
  end

  # Helper function to format time ago
  defp format_time_ago(timestamp) do
    now = DateTime.utc_now()
    diff = DateTime.diff(now, timestamp, :second)

    cond do
      diff < 60 -> "#{diff}s ago"
      diff < 3600 -> "#{div(diff, 60)}m ago"
      diff < 86400 -> "#{div(diff, 3600)}h ago"
      true -> "#{div(diff, 86400)}d ago"
    end
  end
end
