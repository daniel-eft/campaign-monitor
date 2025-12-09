defmodule CampaignMonitorWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :campaign_monitor

  @session_options [
    store: :cookie,
    key: "_campaign_monitor_key",
    signing_salt: "17XG+0jb",
    same_site: "Lax"
  ]

  socket "/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]],
    longpoll: [connect_info: [session: @session_options]]
  plug Plug.Static,
    at: "/",
    from: :campaign_monitor,
    gzip: not code_reloading?,
    only: CampaignMonitorWeb.static_paths(),
    raise_on_missing_only: code_reloading?
  if code_reloading? do
    socket "/phoenix/live_reload/socket", Phoenix.LiveReloader.Socket
    plug Phoenix.LiveReloader
    plug Phoenix.CodeReloader
    plug Phoenix.Ecto.CheckRepoStatus, otp_app: :campaign_monitor
  end

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options
  plug CampaignMonitorWeb.Router
end
