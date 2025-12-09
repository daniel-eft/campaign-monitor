import Config

if database_url = System.get_env("DATABASE_URL") do
  config :campaign_monitor, CampaignMonitor.Repo,
    url: database_url,
    stacktrace: true,
    show_sensitive_data_on_connection_error: true,
    pool_size: 10
else
  config :campaign_monitor, CampaignMonitor.Repo,
    username: "postgres",
    password: "postgres",
    hostname: "localhost",
    database: "campaign_monitor_dev",
    stacktrace: true,
    show_sensitive_data_on_connection_error: true,
    pool_size: 10
end

config :campaign_monitor, CampaignMonitorWeb.Endpoint,
  http: [ip: {0, 0, 0, 0}, port: 4000],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "CatyLDn3L7SVsW9UPvJ9aRPF7X+uxoPOZgSfjtPIavnKLVNOV4X5qmkV3yek6YzK",
  watchers: [
    esbuild: {Esbuild, :install_and_run, [:campaign_monitor, ~w(--sourcemap=inline --watch)]},
    tailwind: {Tailwind, :install_and_run, [:campaign_monitor, ~w(--watch)]}
  ]

config :campaign_monitor, CampaignMonitorWeb.Endpoint,
  live_reload: [
    web_console_logger: true,
    patterns: [
      # Static assets, except user uploads
      ~r"priv/static/(?!uploads/).*\.(js|css|png|jpeg|jpg|gif|svg)$",
      # Gettext translations
      ~r"priv/gettext/.*\.po$",
      # Router, Controllers, LiveViews and LiveComponents
      ~r"lib/campaign_monitor_web/router\.ex$",
      ~r"lib/campaign_monitor_web/(controllers|live|components)/.*\.(ex|heex)$"
    ]
  ]

config :campaign_monitor, dev_routes: true

config :logger, :default_formatter, format: "[$level] $message\n"

config :phoenix, :stacktrace_depth, 20

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  debug_heex_annotations: true,
  debug_attributes: true,
  enable_expensive_runtime_checks: true
