import Config

config :campaign_monitor, CampaignMonitor.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "campaign_monitor_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2


config :campaign_monitor, CampaignMonitorWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "uMjyuQYKLI+2chiGM5RJS1FDJ8utub62m52at3FbV+M0djm4zyec5/2m/N2OKpH/",
  server: false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  enable_expensive_runtime_checks: true
