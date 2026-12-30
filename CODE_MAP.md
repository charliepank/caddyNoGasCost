# caddyNoGasCost code map

Describes `main` at commit `a99ed7a` (2026-12-07).

## Layout

- `Caddyfile`: global options, then four site blocks.
- `Dockerfile`: pinned `caddy:2.7-alpine`, copies `Caddyfile`, HEALTHCHECK.
- `.github/workflows/build.yml`: validate, build, deploy.

## Shared building blocks

- Global `log { format filter ... }`: replaces `api_key` in logged URLs and deletes the `X-Api-Key` header. Any new `log` block needs the same filter.
- nogascost site block pattern (TLS, `@options` preflight, CORS headers, `handle /*` proxy, `handle /health`): `api.nogascost.com, base.nogascost.com` is the example.
- Plain proxy block: `escrow-me.com`.

There are no snippets and no guard script here, unlike the sibling `caddy` repository.

## Where to extend

- Add a gas payer hostname: copy the `avalanche.nogascost.com` block and change host and upstream.
- Add a plain site: copy the `escrow-me.com` block. The target container must be on `webnet` on the second box and have a conf in `box/lanes/box2/` of the deploy repository.

## Tests

No tests. CI runs `caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile` inside the image named by the Dockerfile's `FROM`.

## Known duplicates

- The two nogascost site blocks are copies of each other apart from host, upstream and health text.
- `api.nogascost.com, base.nogascost.com` and `avalanche.nogascost.com` are also defined in `caddy/Caddyfile` and `caddy/Caddyfile.nogascost` in the sibling repository. The copy in `caddy/Caddyfile` uses `{client_ip}` and imports `no_service_pages`; this one uses `{remote_host}` and has no such guard.
