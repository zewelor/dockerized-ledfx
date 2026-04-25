set dotenv-load := false

# Default target – show available commands
default:
    @just --list

# Check audio setup, start LedFx in foreground
run: check
    @echo "LedFx starting. Open: http://localhost:8888"
    docker compose up --quiet-pull

# Start LedFx in foreground without running checks
up:
    @echo "LedFx starting. Open: http://localhost:8888"
    docker compose up --quiet-pull

# Stop LedFx
down:
    docker compose down

# Restart LedFx container
restart:
    docker compose restart ledfx

# Follow container logs
logs:
    docker compose logs -f ledfx

# Run audio diagnostics
check:
    @./scripts/check-audio.sh

# Show container status
status:
    docker compose ps

# Open shell inside LedFx container
shell:
    docker exec -it ledfx /bin/bash

# Pull latest image and recreate container in foreground
update:
    docker compose pull --quiet
    docker compose up --quiet-pull
