# cask

Personal website for [jesco39.com](https://jesco39.com).

A Go stdlib server with a whisky-amber theme. No external dependencies.

## Run

```bash
go run .
```

Serves at `http://localhost:8081`.

## Build

```bash
go build -o cask .
```

## Deploy

Merges to `main` automatically build and deploy to `dunnage` (`https://jesco39.com`) via GitHub Actions (`.github/workflows/ci.yml`) using GCP Workload Identity Federation (OIDC), with no secrets stored in GitHub. You can also trigger a deploy manually via `workflow_dispatch` on `main`.

- One-time GCP WIF/IAM setup (idempotent): `bash deploy/setup-oidc.sh`

### Manual deploy (fallback)

First time — run the VM setup script once:

```bash
ssh <vm-ip> 'bash -s' < deploy/setup-vm.sh
```

All subsequent manual deploys:

```bash
./deploy.sh jesco39.com
```

See [AGENTS.md](AGENTS.md) for details.
