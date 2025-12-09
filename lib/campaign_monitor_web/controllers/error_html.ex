defmodule CampaignMonitorWeb.ErrorHTML do

  use CampaignMonitorWeb, :html
  def render(template, _assigns) do
    Phoenix.Controller.status_message_from_template(template)
  end
end
