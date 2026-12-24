# cask — agent notes

Quick reference for AI assistants.

Personal website for jesco39.com. Serves a static-feeling single page with a bio, interests, and GitHub link. Lives at `https://jesco39.com`, deployed to the `dunnage` GCP VM (same host as `guest-stay`, GCP project `jesco39-com`).

## Running

```bash
go run .
```

Listens on `http://localhost:8081`.

## Build

```bash
go build
```

## Architecture

| File | Purpose |
|------|---------|
| **main.go** | Server entry; embeds templates and static files; starts on port 8081 |
| **handlers.go** | `handleIndex` — renders `templates/index.html` |
| **templates/index.html** | Page: hero, about, interests (travel/scotch/tech/hockey/football), GitHub link |
| **static/app.css** | Dark theme, whisky/amber palette |
| **static/favicon.svg** | Inline SVG barrel icon |
| **deploy.sh** | Cross-compile + scp + systemd restart — mirrors `guest-stay/deploy.sh` |
| **deploy/cask.service** | systemd unit for the VM |
| **deploy/Caddyfile.snippet** | Caddy apex vhost: `jesco39.com → localhost:8081` |
| **deploy/setup-vm.sh** | One-time VM prep (user, directory, systemd, Caddy block) |

## Deploy

```bash
./deploy.sh https://jesco39.com
```

The script accepts a URL, hostname, or IP:
- **SSH key:** auto-loads `~/.ssh/google_compute_engine`
- **SSH user:** defaults to `jesco`
- **App dir:** `/opt/cask` on the VM

### Finding the VM

```bash
gcloud config set project jesco39-com
gcloud compute instances list
```

Same VM as `guest-stay` (named `dunnage`, zone `us-central1-a`, GCP project `jesco39-com`).

### What deploy.sh does

1. Cross-compiles the Go binary for `linux/amd64`.
2. `scp`s the binary, `templates/`, and `static/` to `/tmp` on the VM.
3. `sudo mv`s them into `/opt/cask` and fixes ownership.
4. `sudo systemctl restart cask`.

### First-time VM prep

Run once before the first `deploy.sh`:

```bash
ssh <vm-ip> 'bash -s' < deploy/setup-vm.sh
```

Also ensure `jesco39.com` has an `A` record pointing at the VM's external IP.
