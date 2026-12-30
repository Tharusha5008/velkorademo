FROM mcr.microsoft.com/dotnet/aspnet:10.0
RUN apt-get update && apt-get install -y --no-install-recommends nginx gettext-base postgresql-client && rm -rf /var/lib/apt/lists/*
WORKDIR /srv/app
COPY app/ ./
COPY nginx.conf.template start.sh /srv/
CMD ["sh", "/srv/start.sh"]
COPY central/ /srv/central/
