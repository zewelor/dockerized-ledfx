set dotenv-load := false

# Default target – show available commands
default:
    @just --list

# Check audio setup, start LedFx in foreground
run: check
    @echo "LedFx starting. Open: http://localhost:8888"
    podman compose up --quiet-pull

# Start LedFx in foreground without running checks
up:
    @echo "LedFx starting. Open: http://localhost:8888"
    podman compose up --quiet-pull

# Stop LedFx
down:
    podman compose down

# Restart LedFx container
restart:
    podman compose restart ledfx

# Follow container logs
logs:
    podman compose logs -f ledfx

# Run audio diagnostics
check:
    @./scripts/check-audio.sh

# Show container status
status:
    podman compose ps

# Open shell inside LedFx container
shell:
    podman exec -it ledfx /bin/bash

# Pull latest image and recreate container in foreground
update:
    podman compose pull --quiet
    podman compose up --quiet-pull
