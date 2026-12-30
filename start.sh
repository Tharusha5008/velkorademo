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
# Render's database login is not a superuser. So that it can update the companies that Velkora Central created,
# it joins the login that owns their databases. On the first start that login does not exist yet.
join_provisioner() {
    PGPASSWORD="$DB_PASSWORD" psql -q -h "$SERVICERAIL_PGHOST" -p "$SERVICERAIL_PGPORT" -U "$SERVICERAIL_PGUSER" -d postgres -v ON_ERROR_STOP=1 -c \
        "do \$\$ begin if exists (select 1 from pg_roles where rolname = 'servicerail_provisioner') then grant servicerail_provisioner to current_user with inherit true, set true; end if; end \$\$"
}
join_provisioner
printf '%s\n' "$DB_PASSWORD" | dotnet ServiceRail.dll setup --demo

envsubst '${PORT} ${PUBLIC_HOST}' < /srv/nginx.conf.template > /tmp/nginx.conf
nginx -c /tmp/nginx.conf &

# ServiceRail must not see Render's PORT, and listens only inside the container.
export PORT=5080 PublicUrl="$RENDER_EXTERNAL_URL" Proxy__Trusted__0=127.0.0.1

# The link to Velkora Central. It waits, because Central may not have finished its own setup yet.
if [ -n "${VELKORA_CENTRAL_APP_KEY:-}" ]; then
    (
        export VELKORA_CENTRAL_HOME=/tmp/velkora-central
        export VELKORA_CENTRAL_PGHOST="$SERVICERAIL_PGHOST" VELKORA_CENTRAL_PGPORT="$SERVICERAIL_PGPORT" VELKORA_CENTRAL_PGUSER="$SERVICERAIL_PGUSER"
        mkdir -p "$VELKORA_CENTRAL_HOME"
        printf '{"Database":"","AppKey":"%s"}' "$VELKORA_CENTRAL_APP_KEY" > "$VELKORA_CENTRAL_HOME/settings.json"
        until printf '%s\n' "$DB_PASSWORD" | dotnet /srv/central/VelkoraCentral.dll connect servicerail "$RENDER_EXTERNAL_URL" /tmp/velkora/central-key.json; do
            echo "Waiting for Velkora Central to finish its setup. Trying again in 20 seconds."
            sleep 20
        done
        printf '%s\n' "$DB_PASSWORD" | dotnet ServiceRail.dll connector-setup /tmp/velkora/central-key.json
        join_provisioner
        unset DB_PASSWORD VELKORA_CENTRAL_APP_KEY
        while true; do dotnet ServiceRail.dll connector --quiet || true; sleep 10; done
    ) &
fi
unset DB_PASSWORD VELKORA_CENTRAL_APP_KEY
exec dotnet ServiceRail.dll
