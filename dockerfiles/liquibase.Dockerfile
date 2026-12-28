# lpm releases lag behind Go security fixes, so build it with a patched Go.
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS lpm
ARG TARGETARCH
# v0.3.9
ADD https://github.com/liquibase/liquibase-package-manager.git#da366fdecd72f6afc29e60624fa28bfc62398fec /src
WORKDIR /src
RUN CGO_ENABLED=0 GOOS=linux GOARCH=$TARGETARCH go build -trimpath -ldflags="-s -w" -o /lpm ./cmd/lpm

FROM liquibase/liquibase:latest
LABEL org.opencontainers.image.source=https://github.com/kestra-io/plugin-liquibase
LABEL org.opencontainers.image.description="Liquibase OSS image with common JDBC drivers pre-installed (Postgres, MySQL, MariaDB, MSSQL, DB2, Sybase, SQLite)."

USER root
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
COPY --from=lpm /lpm /liquibase/bin/lpm
USER liquibase:liquibase

# we add common drivers with Liquibase Package Manager (LPM)
RUN lpm add postgresql --global \
    && lpm add mysql --global \
    && lpm add mariadb@3.5.11 --global \
    && lpm add mssql --global \
    && lpm add db2 --global \
    && lpm add sybase --global \
    && lpm add sqlite --global
