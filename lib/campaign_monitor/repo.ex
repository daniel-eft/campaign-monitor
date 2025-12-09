defmodule CampaignMonitor.Repo do
  use Ecto.Repo,
    otp_app: :campaign_monitor,
    adapter: Ecto.Adapters.Postgres
end
