# caddy-nogascost as an image: pinned Caddy with this repo's Caddyfile baked in, built by CI and
# named by commit, so the box runs exactly what was reviewed and nothing is copied onto it.
#
# ⚠️ PINNED, and the same version the box already ran. Bump it here, deliberately, and tag.
FROM caddy:2.7-alpine

COPY Caddyfile /etc/caddy/Caddyfile

# Healthy means Caddy is listening with this config loaded: a plain-HTTP request for a real site
# gets that site's redirect to HTTPS. (The admin API is off, and a config Caddy cannot load stops
# the process, which the box's deploy also sees.) busybox nc, because the image has no curl.
HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
  CMD printf 'HEAD /health HTTP/1.0\r\nHost: api.nogascost.com\r\n\r\n' | nc -w 3 127.0.0.1 80 | head -1 | grep -qE '^HTTP/1\.[01] (30[178]|200)'

CMD ["caddy", "run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
