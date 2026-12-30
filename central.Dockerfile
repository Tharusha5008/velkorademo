FROM mcr.microsoft.com/dotnet/aspnet:10.0
RUN apt-get update && apt-get install -y --no-install-recommends nginx gettext-base && rm -rf /var/lib/apt/lists/*
WORKDIR /srv/central
COPY central/ ./
COPY central-nginx.conf.template central-start.sh /srv/
CMD ["sh", "/srv/central-start.sh"]
