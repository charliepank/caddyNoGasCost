# caddyNoGasCost reference

Describes `main` at commit `a99ed7a` (2026-12-07).

## What it is for

The reverse proxy on the second box. One container named `caddy-nogascost` terminates TLS for the nogascost.com gas payer hostnames and for escrow-me.com, and routes them to containers on that box. The image is pinned Caddy with `Caddyfile` baked in.

## What it owns

Which hostname reaches which container on the second box. Redaction of the `api_key` query value and the `X-Api-Key` header in its own logs.

## Interface

All routes are in `Caddyfile`. Upstreams are docker container names.

| Host | Path | Goes to |
|---|---|---|
| `api.nogascost.com`, `base.nogascost.com` | `/*` | `gas-payer-service:8080` |
| | `/health` | 200 `NoGasCost API OK` |
| `avalanche.nogascost.com` | `/*` | `avalanche-gas-payer-service:8080` |
| | `/health` | 200 `NoGasCost Avalanche OK` |
| `escrow-me.com` | everything | `whitelabel-demo:3000` |
| `www.escrow-me.com` | everything | 301 to `https://escrow-me.com{uri}` |

- nogascost hosts: any `Origin` is reflected with `Access-Control-Allow-Credentials: true`; `OPTIONS` is answered 204 by Caddy. TLS 1.2 and 1.3.
- Proxied requests carry `X-Real-IP` and `X-Forwarded-For` set to `{remote_host}`; no path prefix is stripped.
- `escrow-me.com` has no CORS handling and no `/health` route.

How it differs from the sibling `caddy` repository: `caddy` is the main box's proxy for all Stabledrop hosts, with access guards (`no_service_pages`, `only_us`, Cloudflare-only) and a guard script. This repository has none of those, pins a different Caddy version (`caddy:2.7-alpine`), and serves only the hosts above. `caddy/Caddyfile` also contains blocks for the nogascost hostnames (plus `baseSepolia` and `avalanchefuji`, which are absent here); which box answers is decided by DNS (not verified here).

## Served OpenAPI

none

## What it calls

`gas-payer-service:8080`, `avalanche-gas-payer-service:8080`, `whitelabel-demo:3000` on the docker network `webnet`. ACME for certificates (Caddy default).

## Configuration

- `Caddyfile` reads no environment variables. The workflow sets `CADDY_DEBUG`, `GIT_TAG`, `GIT_SHA` on the container.
- GitHub environment `production`: vars `VM_IP`, `SERVICE_NAME` (`caddy-nogascost`), `DEPLOY_HOST_KEY`. Repository secret `DEPLOY_SSH_KEY`, passed explicitly because this repository is in another GitHub account from the deploy workflow.
- Ports 80/443 and volumes `caddy_nogascost_data`, `caddy_nogascost_config` are granted by `box/lanes/box2/caddy-nogascost.conf` in the deploy repository (image `ghcr.io/charliepank/caddynogascost`).

## Release

`.github/workflows/build.yml`. A `'v*'` tag validates the Caddyfile, builds and pushes `ghcr.io/<repository, lower case>:<short sha>` (amd64 and arm64) and deploys through the standard deploy workflow with environment `production`. A pull request to `main` touching `Caddyfile` or `Dockerfile` only validates. No other tag pattern triggers anything. The image HEALTHCHECK requests `/health` for host `api.nogascost.com` on port 80.
