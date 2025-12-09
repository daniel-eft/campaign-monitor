defmodule CampaignMonitorWeb.PageController do
  use CampaignMonitorWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
