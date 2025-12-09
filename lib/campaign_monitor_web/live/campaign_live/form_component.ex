defmodule CampaignMonitorWeb.CampaignLive.FormComponent do
  use CampaignMonitorWeb, :live_component

  alias CampaignMonitor.Campaigns

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <.form
        for={@form}
        id="campaign-form"
        phx-target={@myself}
        phx-change="validate"
        phx-submit="save"
        class="space-y-6"
      >
        <!-- Name Input -->
        <div>
          <label for="campaign-name" class="block text-sm font-semibold text-base-content mb-2">
            Campaign Name
          </label>
          <.input
            field={@form[:name]}
            type="text"
            id="campaign-name"
            placeholder="Enter campaign name"
            class="premium-input"
          />
        </div>
        
    <!-- Daily Budget Input -->
        <div>
          <label for="campaign-budget" class="block text-sm font-semibold text-base-content mb-2">
            Daily Budget
          </label>
          <div class="relative">
            <div class="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
              <span class="text-base-content/60 font-semibold">$</span>
            </div>
            <.input
              field={@form[:daily_budget]}
              type="number"
              id="campaign-budget"
              step="0.01"
              min="0"
              placeholder="0.00"
              class="premium-input pl-12"
            />
          </div>
          <p class="mt-2 text-xs text-base-content/60">
            Set the maximum amount to spend per day on this campaign
          </p>
        </div>
        
    <!-- Status Select -->
        <div>
          <label for="campaign-status" class="block text-sm font-semibold text-base-content mb-2">
            Campaign Status
          </label>
          <.input
            field={@form[:status]}
            type="select"
            id="campaign-status"
            prompt="Choose a status"
            options={[{"Active", "active"}, {"Paused", "paused"}]}
            class="premium-input"
          />
          <p class="mt-2 text-xs text-base-content/60">
            Active campaigns can run traffic simulations
          </p>
        </div>
        
    <!-- Action Buttons -->
        <div class="flex items-center justify-end space-x-3 pt-6 border-t border-base-300">
          <button
            type="button"
            phx-click={JS.patch(@patch)}
            class="px-6 py-3 rounded-xl font-semibold bg-base-200 text-base-content hover:bg-base-300 transition-all duration-300"
          >
            Cancel
          </button>
          <button
            type="submit"
            phx-disable-with="Saving..."
            class="btn-premium"
          >
            <span class="relative z-10 flex items-center">
              <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M5 13l4 4L19 7"
                />
              </svg>
              Save Campaign
            </span>
          </button>
        </div>
      </.form>
    </div>
    """
  end

  @impl true
  def update(%{campaign: campaign} = assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn ->
       to_form(Campaigns.change_campaign(campaign))
     end)}
  end

  @impl true
  def handle_event("validate", %{"campaign" => campaign_params}, socket) do
    changeset = Campaigns.change_campaign(socket.assigns.campaign, campaign_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"campaign" => campaign_params}, socket) do
    save_campaign(socket, socket.assigns.action, campaign_params)
  end

  defp save_campaign(socket, :edit, campaign_params) do
    case Campaigns.update_campaign(socket.assigns.campaign, campaign_params) do
      {:ok, campaign} ->
        notify_parent({:saved, campaign})

        {:noreply,
         socket
         |> put_flash(:info, "Campaign updated successfully")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_campaign(socket, :new, campaign_params) do
    case Campaigns.create_campaign(campaign_params) do
      {:ok, campaign} ->
        notify_parent({:saved, campaign})

        {:noreply,
         socket
         |> put_flash(:info, "Campaign created successfully")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
end
