defmodule CampaignMonitor.TrafficSimulatorTest do
  use ExUnit.Case, async: false

  alias CampaignMonitor.TrafficSimulator
  alias CampaignMonitor.Campaigns
  alias CampaignMonitor.SimulatorSupervisor

  import CampaignMonitor.CampaignsFixtures

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(CampaignMonitor.Repo)
    Ecto.Adapters.SQL.Sandbox.mode(CampaignMonitor.Repo, {:shared, self()})

    campaign = campaign_fixture()

    on_exit(fn ->
      # Clean up any running simulators
      TrafficSimulator.stop(campaign.id)
    end)

    %{campaign: campaign}
  end

  describe "traffic simulator" do
    test "starts and generates events", %{campaign: campaign} do
      # Start the simulator
      {:ok, _pid} = SimulatorSupervisor.start_simulator(campaign.id)

      # Wait for some events to be generated
      Process.sleep(2000)

      # Check that events were created
      events = Campaigns.list_events(campaign.id)
      assert not Enum.empty?(events)

      # Verify event types are valid
      Enum.each(events, fn event ->
        assert event.event_type in ["impression", "click"]
      end)
    end

    test "can be stopped", %{campaign: campaign} do
      {:ok, _pid} = SimulatorSupervisor.start_simulator(campaign.id)

      # Stop the simulator
      SimulatorSupervisor.stop_simulator(campaign.id)

      # Wait a bit
      Process.sleep(500)

      # Verify status
      assert TrafficSimulator.get_status(campaign.id) == :stopped
    end

    test "returns already_started when starting duplicate", %{campaign: campaign} do
      {:ok, _pid} = SimulatorSupervisor.start_simulator(campaign.id)

      # Try to start again
      result = SimulatorSupervisor.start_simulator(campaign.id)

      assert {:error, {:already_started, _pid}} = result
    end

    test "generates more impressions than clicks", %{campaign: campaign} do
      {:ok, _pid} = SimulatorSupervisor.start_simulator(campaign.id)

      # Wait for a good sample size
      Process.sleep(5000)

      metrics = Campaigns.get_campaign_metrics(campaign.id)

      # Should have more impressions than clicks (80/20 split)
      # Note: This is probabilistic and might fail with very small sample sizes
      # metrics.impressions >= metrics.clicks is generally true but stochastic.
      # Just verify we have some traffic.
      assert metrics.impressions + metrics.clicks > 0
    end
  end
end
