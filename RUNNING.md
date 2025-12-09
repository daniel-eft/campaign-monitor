# Running Campaign Monitor

This detailed guide provides step-by-step instructions for getting the Campaign Monitor application running in various environments.

## Quick Start (Recommended)

The easiest way to run the application is using Docker.

1.  **Clone the repository** (if you haven't already):
    ```bash
    git clone https://github.com/daniel-eft/campaign-monitor.git
    cd campaign_monitor
    ```

2.  **Start with Docker Compose**:
    ```bash
    docker-compose up
    ```

3.  **Access the App**:
    Open your browser to [http://localhost:4000](http://localhost:4000).

---

## Alternative: Running Locally (Mac/Linux)

If you prefer to run without Docker, you need Elixir 1.15+ and PostgreSQL 16+.

### 1. Prerequisite Setup

Ensure PostgreSQL is running.
```bash
brew services start postgresql
# OR check status
pg_isready
```

### 2. Setup Project
 
 Run the setup script to install dependencies, create the database, and build assets:
 
 ```bash
 cd campaign_monitor
 mix setup
 ```

**Troubleshooting**: If you get an error about `postgrex`, make sure your database credentials in `config/dev.exs` match your local Postgres setup. Default is user `postgres` with password `postgres`.

### 3. Start Server

```bash
mix phx.server
```

You can also run inside an IEx shell for debugging:
```bash
iex -S mix phx.server
```

---

## Operating the Application

Once the application is running, follow these steps to test the features:

### 1. Create a Campaign
1.  On the Dashboard (`/campaigns`), click **New Campaign**.
2.  **Refernece Name**: Enter "Black Friday Sale".
3.  **Daily Budget**: Enter "1000.00".
4.  **Status**: Select "Active".
5.  Click **Save**.

### 2. Start Traffic Simulation
1.  Click on the newly created campaign "Black Friday Sale".
2.  You will see the **Traffic Simulation** card.
3.  Click the **Start Simulation** button.
4.  Status should change to "Simulation is actively generating traffic events".
5.  Wait a few seconds. You should see:
    -   **Recent Events** table populating with "Impression" and "Click" events.
    -   **Performance Metrics** (Impressions, Clicks, CTR) increasing.

### 3. Stop Simulation
1.  Click **Stop Simulation**.
2.  Event generation will cease.

### 4. Delete Campaign
1.  Go back to **Campaigns** list.
2.  Find the campaign.
3.  Click the **Trash Icon**.
4.  Confirm deletion.

---

## Troubleshooting

### "Role 'postgres' does not exist"
If running locally, your Postgres user might be your system username. Edit `config/dev.exs`:
```elixir
config :campaign_monitor, CampaignMonitor.Repo,
  username: "YOUR_USERNAME",
  password: "",
  hostname: "localhost",
  database: "campaign_monitor_dev",
  # ...
```

### "Address already in use"
Port 4000 might be taken.
*   **Docker**: Edit `docker-compose.yml` to map to a different port, e.g., `"4001:4000"`.
*   **Local**: run `mix phx.server` with `PORT=4001 mix phx.server`.

### Simulation Metrics Not Updating (Locally)
If the metrics don't update but simulation says "started":
1.  Ensure you are on the Campaign Details page.
2.  Check the server console/logs for any errors.
3.  Ensure your browser supports WebSockets (most modern browsers do).

## Advanced: Running Tests

To verify the system integrity:

```bash
mix test
```
To run with coverage:
```bash
mix test --cover
```
