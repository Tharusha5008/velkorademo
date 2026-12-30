#!/bin/sh
set -eu
: "${RENDER_EXTERNAL_URL:?}" "${VELKORA_CENTRAL_APP_KEY:?}" "${DB_PASSWORD:?}"
export PORT="${PORT:-10000}"
export PUBLIC_HOST="${RENDER_EXTERNAL_URL#https://}"
export VELKORA_CENTRAL_HOME=/tmp/velkora-central
export VELKORA_CENTRAL_URL="$RENDER_EXTERNAL_URL"

# The free plan has no disk, so the settings file is written again at every start.
mkdir -p "$VELKORA_CENTRAL_HOME"
umask 077
printf '{"Database":"","AppKey":"%s"}' "$VELKORA_CENTRAL_APP_KEY" > "$VELKORA_CENTRAL_HOME/settings.json"

# Creates or updates the database. The owner is added only the first time, and the link is shown then.
printf '%s\n%s\n%s\n' "$DB_PASSWORD" "${CENTRAL_OWNER_NAME:-}" "${CENTRAL_OWNER_EMAIL:-}" | dotnet VelkoraCentral.dll setup

# Lost the link, password or phone: set CENTRAL_NEW_LINK=yes, deploy, open the link, then remove it.
if [ "${CENTRAL_NEW_LINK:-}" = yes ]; then
    printf '%s\n%s\n%s\n' "$DB_PASSWORD" "$CENTRAL_OWNER_EMAIL" "Requested in Render by the person who runs the demo" | dotnet VelkoraCentral.dll new-owner-link
fi

envsubst '${PORT} ${PUBLIC_HOST}' < /srv/central-nginx.conf.template > /tmp/nginx.conf
nginx -c /tmp/nginx.conf &

unset DB_PASSWORD
export PORT=5090 PublicUrl="$RENDER_EXTERNAL_URL" Proxy__Trusted__0=127.0.0.1 NoBackups=true
exec dotnet VelkoraCentral.dll
