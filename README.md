# Campaign Monitor

A Phoenix LiveView application for monitoring and simulating campaign traffic in real-time.

## Screenshots

### Home Page
![Traffic Simulation](assets/screenshots/main_page.png)

### Campaign List
![Campaign List](assets/screenshots/campaign_list_page.png)

### Campaign Detail (Real-time updates)
![Campaign Detail](assets/screenshots/campaign_page.png)


## Features

- **Campaign Management**: Create, update, and delete campaigns with budget and status controls
- **Live Traffic Simulation**: Simulate real-time impressions and clicks using GenServer-powered traffic generation
- **Real-time Metrics Dashboard**: Track impressions, clicks, and CTR with live-updating dashboards via Phoenix PubSub
- **Resilient Architecture**: Supervised traffic simulators with automatic crash recovery
- **Dockerized**: Complete Docker setup for both development and production environments

## Tech Stack

- **Elixir 1.15.7** / **Erlang 26.1.2**
- **Phoenix 1.8** with LiveView
- **PostgreSQL 16**
- **Docker & Docker Compose**

## Quick Start

### Prerequisites

- Docker and Docker Compose installed
- OR Elixir 1.15+ and PostgreSQL 16+ installed locally

### Running with Docker (Recommended)

1. Clone the repository:
```bash
git clone https://github.com/daniel-eft/campaign-monitor.git
cd campaign_monitor
```

2. Start the application with Docker Compose:
```bash
docker-compose up
```

3. The application will be available at [http://localhost:4000](http://localhost:4000)

The database will be automatically created and migrated on first run.

### Running Locally

1. Run the setup script (installs dependencies, creates DB, builds assets):
```bash
cd campaign_monitor
mix setup
```

2. Start the Phoenix server:
```bash
mix phx.server
```

3. Visit [http://localhost:4000](http://localhost:4000)

## Usage

### Creating a Campaign

1. Navigate to the Campaigns page
2. Click "New Campaign"
3. Fill in:
   - **Name**: Campaign identifier
   - **Daily Budget**: Budget in dollars (e.g., 100.00)
   - **Status**: Active or Paused

### Simulating Traffic

1. Click on a campaign to view details
2. Click "Start Simulation" to begin generating traffic
3. Watch real-time events appear in the table
4. Metrics (Impressions, Clicks, CTR) update automatically
5. Click "Stop Simulation" to pause traffic generation

### Viewing Metrics

The campaign detail page shows:
- **Total Impressions**: Count of all impression events
- **Total Clicks**: Count of all click events
- **CTR (Click-Through Rate)**: Percentage calculated as (clicks / impressions) × 100

## Architecture

### Supervision Tree

```
Application.Supervisor
├── Repo
├── PubSub
├── Registry (SimulatorRegistry)
├── DynamicSupervisor (SimulatorSupervisor)
│   └── TrafficSimulator (one per active campaign)
└── Endpoint
```

### Key Components

- **Campaigns Context**: Business logic for CRUD operations and metrics
- **TrafficSimulator GenServer**: Generates random traffic events (80% impressions, 20% clicks)
- **SimulatorSupervisor**: Manages simulator lifecycle with automatic restart on crash
- **LiveView Pages**: Real-time UI updates via PubSub subscriptions

See [DECISIONS.md](DECISIONS.md) for detailed architecture decisions and trade-offs.

## Detailed Instructions

For step-by-step guides on running locally, troubleshooting, and using the simulator, see [RUNNING.md](RUNNING.md).

## Testing

Run the test suite:

```bash
mix test
```

Run tests with coverage:

```bash
mix test --cover
```

### Test Coverage

- **Campaigns Context**: CRUD operations, validation, metrics calculation
- **Traffic Simulator**: Start/stop, event generation, error handling
- **Fixtures**: Test data helpers for campaigns and events

## Docker

### Development

The `docker-compose.yml` provides a complete development environment:

- **PostgreSQL 16**: Database with health checks
- **Phoenix App**: Live reload enabled, mounted volumes for code changes

```bash
docker-compose up
```

### Production

Build the production image:

```bash
docker build -t campaign_monitor:latest .
```

Run with environment variables:

```bash
docker run -e DATABASE_URL=ecto://user:pass@host/db \
           -e SECRET_KEY_BASE=your-secret-key \
           -p 4000:4000 \
           campaign_monitor:latest
```

## Configuration

### Environment Variables

- `DATABASE_URL`: PostgreSQL connection string (default: `ecto://postgres:postgres@db/campaign_monitor_dev`)
- `SECRET_KEY_BASE`: Phoenix secret key base (generate with `mix phx.gen.secret`)
- `PHX_HOST`: Hostname for the application (default: `localhost`)
- `PHX_PORT`: Port to run the server on (default: `4000`)

### Database Configuration

Edit `config/dev.exs` or `config/runtime.exs` to customize database settings.

## Project Structure

```
campaign_monitor/
├── lib/
│   ├── campaign_monitor/
│   │   ├── campaigns/          # Domain context
│   │   │   ├── campaign.ex     # Campaign schema
│   │   │   └── event.ex        # Event schema
│   │   ├── campaigns.ex        # Context API
│   │   ├── traffic_simulator.ex # GenServer for traffic
│   │   └── simulator_supervisor.ex # DynamicSupervisor
│   └── campaign_monitor_web/
│       ├── live/
│       │   └── campaign_live/  # LiveView pages
│       └── router.ex
├── priv/
│   └── repo/
│       └── migrations/         # Database migrations
├── test/                       # Test suite
├── Dockerfile                  # Production image
├── Dockerfile.dev              # Development image
├── docker-compose.yml          # Dev environment
└── DECISIONS.md                # Architecture decisions
```

## Development

### Adding New Features

1. Generate migrations: `mix ecto.gen.migration migration_name`
2. Create schemas in `lib/campaign_monitor/`
3. Add context functions in the appropriate context module
4. Create LiveView pages in `lib/campaign_monitor_web/live/`
5. Add routes in `router.ex`
6. Write tests in `test/`

### Code Quality

Format code:
```bash
mix format
```

Run static analysis:
```bash
mix credo
```

## Troubleshooting

### Database Connection Issues

If you see database connection errors:

```bash
# With Docker
docker-compose down -v
docker-compose up

# Locally
mix ecto.reset
```

### Port Already in Use

Change the port in `docker-compose.yml` or `config/dev.exs`:

```yaml
# docker-compose.yml
ports:
  - "4001:4000"  # Use port 4001 instead
```

### Simulator Not Starting

Check logs for errors:

```bash
# With Docker
docker-compose logs -f app

# Locally
# Check the terminal running mix phx.server
```

## Contributing

For production use, consider:

- Adding authentication and authorization
- Implementing event pagination and archiving
- Adding charting/visualization
- Implementing budget tracking and alerts
- Adding telemetry and monitoring