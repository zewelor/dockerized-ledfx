# LedFx Docker + PipeWire

Quick-start setup for running [LedFx](https://ledfx.app) in Docker with PipeWire audio passthrough.

## What's inside

- `docker-compose.yml` – runs official `ghcr.io/ledfx/ledfx:latest` with host network and PipeWire PulseAudio socket
- `scripts/check-audio.sh` – diagnostic tool for audio setup
- `justfile` – one-command targets (`just run`, `just stop`, etc.)

## Prerequisites

- [just](https://github.com/casey/just) – command runner (if not installed: `cargo install just` or via package manager)
- Docker + Docker Compose
- PipeWire with `pipewire-pulse` running (default on Ubuntu 22.04+, Fedora, etc.)
- Your user in the `docker` group

## Quick start

```bash
cd ~/personal/ledfx
just run
```

Then open: http://localhost:8888

## Just targets

| Target | Description |
|--------|-------------|
| `just run` | Check audio, start LedFx in foreground |
| `just up` | Start LedFx in foreground (skip checks) |
| `just down` | Stop LedFx |
| `just restart` | Restart LedFx container |
| `just logs` | Follow container logs |
| `just check` | Run audio diagnostics only |
| `just status` | Show container status |
| `just shell` | Open shell inside LedFx container |
| `just update` | Pull latest image and recreate |

## Audio input selection

LedFx captures from the **default recording source**. To choose which device:

**GUI:**
```bash
pavucontrol
# Go to Recording tab, pick input for ledfx
```

**CLI:**
```bash
# List sources
pactl list sources short

# Set default
pactl set-default-source <SOURCE_NAME>
```

## How it works

PipeWire exposes a PulseAudio-compatible socket at:

```
/run/user/1000/pulse/native
```

The container mounts this socket (read-only) plus the auth cookie so LedFx can capture audio from the host as a PulseAudio client.

## Troubleshooting

### "Connection refused" or no audio in LedFx

1. Make sure `pipewire-pulse` is active:
   ```bash
   systemctl --user status pipewire-pulse
   ```

2. Verify socket exists:
   ```bash
   just check
   ```

3. Ensure a recording source is selected (see [Audio input selection](#audio-input-selection))

4. Restart container after fixing:
   ```bash
   just restart
   ```

### UI not accessible

LedFx binds to `0.0.0.0:8888` inside the container. With `network_mode: host` it should be available on the host at `http://localhost:8888`. If not, check:

```bash
just logs
```

### Cookie file missing

```bash
# Generate cookie
pactl info
```

Then restart: `just restart`

## Notes

- `network_mode: host` is required for device discovery (WLED, etc.)
- Config is persisted in Docker volume `ledfx-config`
- Clone/entity graphical features do not work in Docker (limitation upstream)

## Links

- [LedFx docs](https://docs.ledfx.app)
- [LedFx GitHub](https://github.com/LedFx/LedFx)
