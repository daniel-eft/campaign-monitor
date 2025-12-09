defmodule CampaignMonitor.SimulatorSupervisor do
  @moduledoc """
  DynamicSupervisor for traffic simulators.
  Provides resilience by restarting crashed simulators.
  """
  use DynamicSupervisor

  def start_link(init_arg) do
    DynamicSupervisor.start_link(__MODULE__, init_arg, name: __MODULE__)
  end

  @impl true
  def init(_init_arg) do
    DynamicSupervisor.init(strategy: :one_for_one)
  end

  def start_simulator(campaign_id) do
    spec = {CampaignMonitor.TrafficSimulator, campaign_id}
    DynamicSupervisor.start_child(__MODULE__, spec)
  end

  def stop_simulator(campaign_id) do
    CampaignMonitor.TrafficSimulator.stop(campaign_id)
  end
end
