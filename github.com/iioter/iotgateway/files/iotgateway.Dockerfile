# syntax=docker/dockerfile:1
#
# The repository's own Dockerfile is two lines of COPY: it expects an `app/`
# folder beside it, holding the extracted linux-x64 archive of a GitHub release
# (`app` is in .gitignore, so a clone has nothing to copy and the build fails).
# This builds that image from the project's published archive of the current
# release instead, and adds the two things the recipe's seed needs: the sqlite3
# CLI for the application's own SQLite database, and a pristine copy of the
# shipped database to restore when the volume is empty.
FROM debian:bookworm-slim AS release

# The release the repository's Dockerfile is written for: aspnet:8.0, a
# self-contained net8.0 publish. Overridable so an operator can pin another one.
ARG IOTGATEWAY_VERSION=3.0.1

RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates unzip \
 && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /tmp/release.zip \
      "https://github.com/iioter/iotgateway/releases/download/v${IOTGATEWAY_VERSION}/iotgateway-${IOTGATEWAY_VERSION}-linux-x64.zip" \
 && mkdir -p /release /app \
 && unzip -q /tmp/release.zip -d /release \
 && cp -a "/release/iotgateway-${IOTGATEWAY_VERSION}-linux-x64/." /app/ \
 && rm -rf /tmp/release.zip /release


FROM mcr.microsoft.com/dotnet/aspnet:8.0

# The app keeps everything in one SQLite file, and the seed writes the login
# into it with this CLI.
RUN apt-get update && apt-get install -y --no-install-recommends sqlite3 \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=release /app /app

# The published zip is made on Windows, so its apphost arrives without the
# executable bit; `COPY app /app` in the repository's own Dockerfile has the
# same problem with the same folder.
RUN chmod 755 /app/IoTGateway

# data/iotgateway.db as the release ships it: roles, menus and the default admin.
COPY --from=release /app/data/iotgateway.db /opt/iotgateway-seed/iotgateway.db

ENV TZ=Etc/UTC
# The console; 1888 (MQTT over TCP/WebSocket) and 503 (Modbus slave) stay inside
# the account's network, as the repository's Dockerfile exposes them.
EXPOSE 518

# The self-contained publish's own apphost, as the repository's Dockerfile runs it.
ENTRYPOINT ["/app/IoTGateway"]
