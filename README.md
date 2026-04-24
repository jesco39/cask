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

First time — run the VM setup script once:

```bash
ssh <vm-ip> 'bash -s' < deploy/setup-vm.sh
```

All subsequent deploys:

```bash
./deploy.sh jesco39.com
```

See [AGENTS.md](AGENTS.md) for details.
