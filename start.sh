#!/bin/sh
set -eu
: "${RENDER_EXTERNAL_URL:?}" "${SERVICERAIL_APP_KEY:?}" "${DB_PASSWORD:?}"
export PORT="${PORT:-10000}"
export PUBLIC_HOST="${RENDER_EXTERNAL_URL#https://}"
export SERVICERAIL_HOME=/tmp/velkora

# The free plan has no disk, so the settings file is written again at every start.
mkdir -p "$SERVICERAIL_HOME"
umask 077
printf '{"Database":"","AppKey":"%s"}' "$SERVICERAIL_APP_KEY" > "$SERVICERAIL_HOME/settings.json"

# Creates or updates the databases. The demo company is added only the first time.
printf '%s\n' "$DB_PASSWORD" | dotnet ServiceRail.dll setup --demo

envsubst '${PORT} ${PUBLIC_HOST}' < /srv/nginx.conf.template > /tmp/nginx.conf
nginx -c /tmp/nginx.conf &

# ServiceRail must not see Render's PORT, and listens only inside the container.
unset DB_PASSWORD
export PORT=5080 PublicUrl="$RENDER_EXTERNAL_URL" Proxy__Trusted__0=127.0.0.1
exec dotnet ServiceRail.dll
