# DECISIONS.md

## Architecture & Design Decisions

### 1. Traffic Simulation with GenServer

**Decision**: Use a GenServer per campaign for traffic simulation, managed by a DynamicSupervisor.

**Rationale**:
- **Isolation**: Each campaign's traffic simulator runs in its own process, preventing one campaign's issues from affecting others
- **Concurrency**: Multiple campaigns can generate traffic simultaneously without blocking each other
- **State Management**: GenServer provides clean state management for each simulator's configuration
- **Supervision**: DynamicSupervisor allows simulators to be started/stopped on demand

**Implementation Details**:
- Each simulator is registered in a Registry using the campaign ID as the key
- Events are generated at random intervals (500ms-2s) to simulate realistic traffic patterns
- 80/20 split between impressions and clicks to mimic real-world CTR

**Trade-offs**:
- More memory overhead than a single process handling all campaigns
- Requires proper cleanup when campaigns are deleted
- Registry lookup adds minimal latency

### 2. Resilience & Error Handling

**Decision**: Implement a supervision tree with DynamicSupervisor and error recovery in the GenServer.

**Error Handling Strategy**:

1. **Supervisor Level**:
   - DynamicSupervisor with `:one_for_one` strategy
   - If a simulator crashes, only that specific simulator restarts
   - Other campaigns continue unaffected

2. **GenServer Level**:
   - Wrapped event creation in try/rescue block
   - Errors are logged but don't crash the simulator
   - Simulator continues generating events even if individual events fail

3. **Database Level**:
   - Foreign key constraints ensure data integrity
   - Cascade delete removes events when campaigns are deleted

**What Happens When**:
- **Simulator crashes**: DynamicSupervisor restarts it automatically
- **Database connection fails**: Event creation fails gracefully, logged, simulator continues
- **Invalid event data**: Changeset validation catches it, error logged, simulator continues
- **Campaign deleted**: Events cascade delete, simulator can be stopped manually

**Future Improvements**:
- Add exponential backoff for repeated failures
- Implement circuit breaker pattern for database issues
- Add telemetry for monitoring simulator health
- Persist simulator state to resume after crashes

### 3. Real-time Updates with PubSub

**Decision**: Use Phoenix.PubSub for broadcasting events to LiveView clients.

**Rationale**:
- **Decoupling**: Simulators don't need to know about LiveView processes
- **Scalability**: PubSub works across distributed nodes
- **Efficiency**: Only clients viewing a specific campaign receive updates

**Implementation**:
- Each campaign has a topic: `"campaign:#{campaign_id}"`
- Simulators broadcast `{:new_event, event}` messages
- LiveView subscribes on mount and updates UI on message receipt

**Trade-offs**:
- Slight delay between event creation and UI update (acceptable for this use case)
- All connected clients receive updates (could be optimized with user-specific filtering)

### 4. Database Schema

**Decision**: Simple normalized schema with two tables (campaigns, events).

**Schema Design**:
```
campaigns
  - id (primary key)
  - name
  - daily_budget (decimal)
  - status (string: "active" | "paused")
  - timestamps

events
  - id (primary key)
  - campaign_id (foreign key -> campaigns)
  - event_type (string: "impression" | "click")
  - timestamp (utc_datetime)
  - timestamps
```

**Rationale**:
- **Simplicity**: Easy to understand and query
- **Flexibility**: Can add more event types without schema changes
- **Performance**: Indexed on campaign_id, event_type, and timestamp for fast queries

**Trade-offs**:
- Metrics are calculated on-the-fly (could be cached or pre-aggregated)
- Event table will grow large over time (could implement archiving/partitioning)
- No event deduplication (acceptable for simulation, would need UUIDs in production)

### 5. LiveView Architecture

**Decision**: Separate LiveViews for index (list) and show (detail) pages.

**Rationale**:
- **Separation of Concerns**: List page doesn't need real-time updates, detail page does
- **Performance**: Only subscribe to PubSub when viewing a specific campaign
- **User Experience**: Modal forms for create/edit keep users in context

**Implementation**:
- Index page uses streams for efficient list rendering
- Show page subscribes to PubSub and updates on new events
- Form component shared between both pages

### 6. Testing Strategy

**What I Chose to Test**:

1. **Campaigns Context** (Unit Tests):
   - CRUD operations
   - Validation logic (status, budget)
   - Metrics calculation
   - Edge cases (zero impressions, negative budget)

2. **Traffic Simulator** (Integration Tests):
   - Start/stop functionality
   - Event generation
   - Duplicate start handling
   - Impression/click ratio

**Why These Areas**:
- **Business Logic**: Metrics calculation is critical for correctness
- **State Management**: Simulator lifecycle needs to work reliably
- **Data Integrity**: Validation prevents invalid data

**Not Tested** (but would be in production):
- LiveView interactions (would use Phoenix.LiveViewTest)
- PubSub message delivery
- Concurrent simulator behavior
- Database performance under load

### 7. Docker Setup

**Decision**: Multi-stage Dockerfile for production, separate dev Dockerfile.

**Rationale**:
- **Production**: Multi-stage build keeps image small (~50MB vs ~500MB)
- **Development**: Separate Dockerfile with live reload and debugging tools
- **Consistency**: Docker Compose ensures database is always available

**Implementation**:
- Production: Alpine-based, compiled release
- Development: Full Elixir environment with inotify for live reload
- PostgreSQL in separate container with health checks

## Trade-offs Summary

| Decision | Benefit | Cost |
|----------|---------|------|
| GenServer per campaign | Isolation, concurrency | Memory overhead |
| On-the-fly metrics | Simple, always accurate | Slower for large datasets |
| PubSub for updates | Decoupled, scalable | Slight latency |
| Simple schema | Easy to understand | May need optimization later |
| No event deduplication | Simpler code | Not production-ready |
| Docker multi-stage | Small image size | Longer build time |

## Conclusion

This implementation prioritizes **simplicity, resilience, and real-time updates** while maintaining production-quality patterns. The architecture is designed to be extended easily while keeping the core functionality robust and testable.

The use of OTP principles (GenServer, Supervisor, Registry) ensures the system can handle failures gracefully, and Phoenix LiveView provides a seamless real-time user experience without complex JavaScript.
