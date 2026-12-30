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

### Automatic deploy (GitHub Actions + GCP OIDC)

Merging to `main` automatically deploys `cask` to `dunnage` via the `deploy` job in `.github/workflows/ci.yml` once the `build` job passes. It can also be triggered manually from the Actions tab via `workflow_dispatch` on `main`.

- **Authentication:** GCP Workload Identity Federation (OIDC) — **zero GitHub secrets** are stored.
- **Scope:** The `github-actions` WIF pool/provider is owner-scoped (`jesco39`) so sibling apps (`nhl-stats`, `whisky`, `guest-stay`) can reuse it, while the `cask-deployer` SA binding is strictly restricted to `jesco39/cask` on `refs/heads/main`. Instance metadata write permissions (`caskDeployerInstance`) are bound only on `dunnage`, and project-level permissions (`caskDeployer`) are limited to read-only metadata and `compute.zoneOperations.get` polling.
- **Binary:** Cross-compiles `GOOS=linux GOARCH=amd64 go build` (self-contained since `main.go` embeds `templates/*` and `static/*` via `//go:embed`), uploads to `~/cask-linux` (avoiding `/tmp` collisions with manual `./deploy.sh`) via `gcloud compute scp` with `--ssh-key-expire-after=5m`, atomically installs to `/opt/cask/cask`, restarts `cask`, and runs a health check against `https://jesco39.com/`.
- **One-time GCP setup:** Run `bash deploy/setup-oidc.sh` (idempotent). Do **not** enable `enable-oslogin=TRUE` on `dunnage` without migrating existing local SSH keys used by `nhl-stats`, `cask`, `whisky`, and `guest-stay` (accepted trade-off: metadata-based SSH grants `cask-deploy` membership in `google-sudoers` on `dunnage`).

### Manual deploy (fallback)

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
