defmodule CampaignMonitor.TrafficSimulator do
  @moduledoc """
  GenServer that simulates traffic events (impressions and clicks) for a campaign.
  Supervised under DynamicSupervisor for resilience.
  """
  use GenServer, restart: :transient
  require Logger

  alias CampaignMonitor.Campaigns
  alias Phoenix.PubSub

  # Client API

  def start_link(campaign_id) do
    GenServer.start_link(__MODULE__, campaign_id, name: via_tuple(campaign_id))
  end

  def stop(campaign_id) do
    case GenServer.whereis(via_tuple(campaign_id)) do
      nil -> :ok
      pid -> GenServer.stop(pid, :normal)
    end
  end

  def get_status(campaign_id) do
    case GenServer.whereis(via_tuple(campaign_id)) do
      nil -> :stopped
      pid -> GenServer.call(pid, :get_status)
    end
  end

  # Server Callbacks

  @impl true
  def init(campaign_id) do
    Logger.info("Starting traffic simulator for campaign #{campaign_id}")

    # Schedule the first event
    schedule_next_event()

    {:ok, %{campaign_id: campaign_id, running: true}}
  end

  @impl true
  def handle_call(:get_status, _from, state) do
    {:reply, :running, state}
  end

  @impl true
  def handle_info(:generate_event, %{campaign_id: campaign_id, running: true} = state) do
    try do
      # Check if campaign is still active before generating events
      campaign = Campaigns.get_campaign!(campaign_id)

      if campaign.status == :active do
        # Randomly generate impression or click (80% impression, 20% click)
        event_type = if :rand.uniform(100) <= 80, do: "impression", else: "click"

        # Create the event
        {:ok, event} =
          Campaigns.create_event(%{
            campaign_id: campaign_id,
            event_type: event_type,
            timestamp: DateTime.utc_now()
          })

        # Broadcast the event to all subscribers
        PubSub.broadcast(
          CampaignMonitor.PubSub,
          "campaign:#{campaign_id}",
          {:new_event, event}
        )

        Logger.debug("Generated #{event_type} for campaign #{campaign_id}")

        # Schedule next event
        schedule_next_event()
      else
        # Campaign is paused, stop generating events but keep the simulator alive
        Logger.info("Campaign #{campaign_id} is paused, skipping event generation")
        schedule_next_event()
      end

      {:noreply, state}
    rescue
      error ->
        Logger.error("Error generating event for campaign #{campaign_id}: #{inspect(error)}")
        # Continue running despite errors
        schedule_next_event()
        {:noreply, state}
    end
  end

  @impl true
  def handle_info(:generate_event, state) do
    # Simulator is paused, don't generate events
    {:noreply, state}
  end

  @impl true
  def terminate(reason, %{campaign_id: campaign_id}) do
    Logger.info(
      "Stopping traffic simulator for campaign #{campaign_id}, reason: #{inspect(reason)}"
    )

    :ok
  end

  # Private Functions

  defp via_tuple(campaign_id) do
    {:via, Registry, {CampaignMonitor.SimulatorRegistry, campaign_id}}
  end

  defp schedule_next_event do
    # Generate events every 500ms to 2 seconds
    delay = :rand.uniform(1500) + 500
    Process.send_after(self(), :generate_event, delay)
  end
end
