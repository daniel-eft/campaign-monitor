# Build stage
FROM elixir:1.17-alpine AS build

# Install build dependencies
RUN apk add --no-cache build-base git nodejs npm gcompat

# Prepare build directory
WORKDIR /app

# Install hex + rebar
RUN mix local.hex --force && \
    mix local.rebar --force

# Set build ENV
ENV MIX_ENV=prod

# Install mix dependencies
COPY mix.exs mix.lock ./
RUN mix deps.get --only $MIX_ENV
RUN mkdir config

# Copy compile-time config files before we compile dependencies
COPY config/config.exs config/${MIX_ENV}.exs config/
RUN mix deps.compile

# Copy application code
COPY priv priv
COPY lib lib
COPY assets assets

# Compile assets
RUN mix assets.deploy

# Compile the release
RUN mix compile

# Changes to config/runtime.exs don't require recompiling the code
COPY config/runtime.exs config/

# Build the release
RUN mix release

# Runtime stage
FROM alpine:3.20 AS app

# Install runtime dependencies
RUN apk add --no-cache libstdc++ openssl ncurses-libs gcompat

WORKDIR /app

# Set runner ENV
ENV MIX_ENV=prod

# Copy the release from build stage
COPY --from=build /app/_build/${MIX_ENV}/rel/campaign_monitor ./

# Create a non-root user
RUN addgroup -g 1000 elixir && \
    adduser -u 1000 -G elixir -s /bin/sh -D elixir && \
    chown -R elixir:elixir /app

USER elixir

CMD ["/app/bin/campaign_monitor", "start"]
