defmodule CampaignMonitorWeb.Router do
  use CampaignMonitorWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CampaignMonitorWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", CampaignMonitorWeb do
    pipe_through :browser

    get "/", PageController, :home

    live "/campaigns", CampaignLive.Index, :index
    live "/campaigns/new", CampaignLive.Index, :new
    live "/campaigns/:id/edit", CampaignLive.Index, :edit

    live "/campaigns/:id", CampaignLive.Show, :show
    live "/campaigns/:id/show/edit", CampaignLive.Show, :edit
  end

  # Other scopes may use custom stacks.
  # scope "/api", CampaignMonitorWeb do
  #   pipe_through :api
  # end
end
