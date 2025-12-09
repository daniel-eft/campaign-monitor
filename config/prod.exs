import Config

config :campaign_monitor, CampaignMonitorWeb.Endpoint,
  cache_static_manifest: "priv/static/cache_manifest.json"

config :campaign_monitor, CampaignMonitorWeb.Endpoint,
  force_ssl: [rewrite_on: [:x_forwarded_proto]]

config :logger, level: :info
