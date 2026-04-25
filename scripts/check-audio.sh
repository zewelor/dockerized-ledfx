#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# check-audio.sh – diagnostics for LedFx + PipeWire/PulseAudio
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok()   { echo -e "${GREEN}[OK]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
fail() { echo -e "${RED}[FAIL]${NC} $*"; }

PULSE_SOCK="/run/user/${UID}/pulse/native"
COOKIE="${HOME}/.config/pulse/cookie"

echo "=== LedFx Audio Diagnostics ==="
echo ""

# 1. Check PipeWire / PulseAudio socket
if [[ -S "$PULSE_SOCK" ]]; then
    ok "PulseAudio socket exists: $PULSE_SOCK"
else
    fail "PulseAudio socket NOT found at $PULSE_SOCK"
    echo "    -> Is pipewire-pulse running? Try: systemctl --user status pipewire-pulse"
    exit 1
fi

# 2. Check cookie
if [[ -f "$COOKIE" ]]; then
    ok "PulseAudio cookie exists: $COOKIE"
else
    warn "PulseAudio cookie NOT found at $COOKIE"
    echo "    -> You may need to run 'pactl info' once to generate it."
fi

# 3. Check pipewire-pulse service
if systemctl --user is-active --quiet pipewire-pulse 2>/dev/null || \
   systemctl --user is-active --quiet pipewire 2>/dev/null; then
    ok "PipeWire/PulseAudio service is active"
else
    warn "PipeWire/PulseAudio service does NOT appear active"
    echo "    -> Try: systemctl --user start pipewire pipewire-pulse"
fi

# 4. Check default recording source
SOURCE=$(pactl info 2>/dev/null | grep "Default Source:" | awk '{print $3}') || true
if [[ -n "${SOURCE:-}" && "$SOURCE" != "n/a" ]]; then
    ok "Default recording source: $SOURCE"
else
    warn "No default recording source set"
    echo "    -> Select input in pavucontrol (Recording tab) or run:"
    echo "       pactl set-default-source <your-mic-name>"
fi

# 5. Check if LedFx container is running
if docker ps --format '{{.Names}}' | grep -qx ledfx; then
    ok "LedFx container is running"
else
    warn "LedFx container is NOT running"
    echo "    -> Start it: docker compose up -d"
fi

echo ""
echo "=== Diagnostics complete ==="
