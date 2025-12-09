defmodule CampaignMonitor.CampaignsTest do
  use CampaignMonitor.DataCase

  alias CampaignMonitor.Campaigns

  describe "campaigns" do
    alias CampaignMonitor.Campaigns.Campaign

    import CampaignMonitor.CampaignsFixtures

    @invalid_attrs %{name: nil, daily_budget: nil, status: nil}

    test "list_campaigns/0 returns all campaigns" do
      campaign = campaign_fixture()
      assert Campaigns.list_campaigns() == [campaign]
    end

    test "get_campaign!/1 returns the campaign with given id" do
      campaign = campaign_fixture()
      assert Campaigns.get_campaign!(campaign.id) == campaign
    end

    test "create_campaign/1 with valid data creates a campaign" do
      valid_attrs = %{name: "Test Campaign", daily_budget: "100.50", status: :active}

      assert {:ok, %Campaign{} = campaign} = Campaigns.create_campaign(valid_attrs)
      assert campaign.name == "Test Campaign"
      assert campaign.daily_budget == Decimal.new("100.50")
      assert campaign.status == :active
    end

    test "create_campaign/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Campaigns.create_campaign(@invalid_attrs)
    end

    test "create_campaign/1 with invalid status returns error changeset" do
      invalid_attrs = %{name: "Test", daily_budget: "100", status: :invalid}
      assert {:error, %Ecto.Changeset{}} = Campaigns.create_campaign(invalid_attrs)
    end

    test "create_campaign/1 with negative budget returns error changeset" do
      invalid_attrs = %{name: "Test", daily_budget: "-10", status: :active}
      assert {:error, %Ecto.Changeset{}} = Campaigns.create_campaign(invalid_attrs)
    end

    test "update_campaign/2 with valid data updates the campaign" do
      campaign = campaign_fixture()
      update_attrs = %{name: "Updated Campaign", daily_budget: "200.75", status: :paused}

      assert {:ok, %Campaign{} = campaign} = Campaigns.update_campaign(campaign, update_attrs)
      assert campaign.name == "Updated Campaign"
      assert campaign.daily_budget == Decimal.new("200.75")
      assert campaign.status == :paused
    end

    test "update_campaign/2 with invalid data returns error changeset" do
      campaign = campaign_fixture()
      assert {:error, %Ecto.Changeset{}} = Campaigns.update_campaign(campaign, @invalid_attrs)
      assert campaign == Campaigns.get_campaign!(campaign.id)
    end

    test "delete_campaign/1 deletes the campaign and stops simulator" do
      campaign = campaign_fixture()

      # Start simulator to verify it gets stopped
      CampaignMonitor.SimulatorSupervisor.start_simulator(campaign.id)

      assert {:ok, %Campaign{}} = Campaigns.delete_campaign(campaign)
      assert_raise Ecto.NoResultsError, fn -> Campaigns.get_campaign!(campaign.id) end

      # Verify simulator is stopped
      # Small sleep to ensure async registry cleanup if needed,
      # though TrafficSimulator.get_status checks via Registry lookups which should be immediate enough
      # or return :stopped if process is dead.
      Process.sleep(100)
      assert CampaignMonitor.TrafficSimulator.get_status(campaign.id) == :stopped
    end

    test "change_campaign/1 returns a campaign changeset" do
      campaign = campaign_fixture()
      assert %Ecto.Changeset{} = Campaigns.change_campaign(campaign)
    end
  end

  describe "events" do
    alias CampaignMonitor.Campaigns.Event

    import CampaignMonitor.CampaignsFixtures

    test "create_event/1 with valid data creates an event" do
      campaign = campaign_fixture()

      valid_attrs = %{
        campaign_id: campaign.id,
        event_type: "impression",
        timestamp: DateTime.utc_now()
      }

      assert {:ok, %Event{} = event} = Campaigns.create_event(valid_attrs)
      assert event.event_type == "impression"
      assert event.campaign_id == campaign.id
    end

    test "list_events/1 returns events sorted by timestamp desc" do
      campaign = campaign_fixture()
      t1 = DateTime.utc_now() |> DateTime.add(-10, :minute)
      t2 = DateTime.utc_now() |> DateTime.add(-5, :minute)

      {:ok, e1} =
        Campaigns.create_event(%{
          campaign_id: campaign.id,
          event_type: "impression",
          timestamp: t1
        })

      {:ok, e2} =
        Campaigns.create_event(%{campaign_id: campaign.id, event_type: "click", timestamp: t2})

      events = Campaigns.list_events(campaign.id)
      # Should be [e2, e1] because e2 is newer
      assert [fetched_e1, fetched_e2] = events
      assert fetched_e1.id == e2.id
      assert fetched_e2.id == e1.id
    end

    test "list_events/1 limits results to 50" do
      campaign = campaign_fixture()

      # Create 55 events
      for _ <- 1..55 do
        event_fixture(campaign.id)
      end

      events = Campaigns.list_events(campaign.id)
      assert length(events) == 50
    end

    test "get_campaign_metrics/1 calculates correct metrics" do
      campaign = campaign_fixture()

      # Create 8 impressions and 2 clicks (25% CTR)
      for _ <- 1..8, do: event_fixture(campaign.id, "impression")
      for _ <- 1..2, do: event_fixture(campaign.id, "click")

      metrics = Campaigns.get_campaign_metrics(campaign.id)

      assert metrics.impressions == 8
      assert metrics.clicks == 2
      assert metrics.ctr == 25.0
    end

    test "get_campaign_metrics/1 returns zero CTR when no impressions" do
      campaign = campaign_fixture()

      metrics = Campaigns.get_campaign_metrics(campaign.id)

      assert metrics.impressions == 0
      assert metrics.clicks == 0
      assert metrics.ctr == 0.0
    end
  end
end
