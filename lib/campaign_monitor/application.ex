defmodule CampaignMonitor.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      CampaignMonitorWeb.Telemetry,
      CampaignMonitor.Repo,
      {DNSCluster, query: Application.get_env(:campaign_monitor, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: CampaignMonitor.PubSub},
      # Registry for traffic simulator processes
      {Registry, keys: :unique, name: CampaignMonitor.SimulatorRegistry},
      # DynamicSupervisor for traffic simulators
      CampaignMonitor.SimulatorSupervisor,
      CampaignMonitorWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: CampaignMonitor.Supervisor]
    Supervisor.start_link(children, opts)
  end
  @impl true
  def config_change(changed, _new, removed) do
    CampaignMonitorWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
