ARG BUILD_FROM=ghcr.io/hassio-addons/base:21.1.1@sha256:862209aff748649e600fc995449849739edc9777e28ffd0b24cf37bc4f39e9fd

# Upstream openNutrition release to package. Keep this in sync with the first three
# parts of the app version in config.yaml (e.g. upstream 0.3.3 -> app 0.3.3.1).
# The digest pins the multi-arch index; Renovate updates both parts.
ARG OPENNUTRITION_VERSION=0.3.3

# hadolint ignore=DL3006
FROM ghcr.io/duartesantos8/opennutrition:${OPENNUTRITION_VERSION}@sha256:1dc9eb3f8ba040313eb82fbb226d82310aa5e8dba029e44f8262b1f62277f03c AS app-src
# hadolint ignore=DL3006
FROM ${BUILD_FROM}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Setup base. psql is used to wait for the external database; node runs the
# upstream standalone Next.js server copied out of the pinned app image.
RUN \
    apk add --no-cache \
        nginx \
        jq \
        curl \
        nodejs \
        postgresql17-client

# Alpine 3.24 keeps Node 24 in `nodejs`. Upstream builds on Node 22; the Next.js
# standalone server runs on 24, and CI asserts the major version.

# Copy root filesystem (S6 services and nginx configuration only)
COPY rootfs /

# Copy the compiled standalone app from the pinned upstream image. There is no
# local copy of the app, so the image cannot drift from OPENNUTRITION_VERSION.
COPY --from=app-src /app /app

# Ensure the runtime data directory exists. Only kept meal photos and app
# options live here; the diary is stored in the external Postgres app.
RUN mkdir -p /data/uploads

# Health check - check the upstream API
HEALTHCHECK CMD ["curl", "--fail", "http://127.0.0.1:3000/api/v1/health"]

# Build arguments
ARG BUILD_ARCH=amd64
ARG BUILD_DATE=unknown
ARG BUILD_DESCRIPTION="Self-hosted food, supplement and body-weight tracking"
ARG BUILD_NAME="OpenNutrition"
ARG BUILD_REF=dev
ARG BUILD_REPOSITORY=giannello/opennutrition-ha
ARG BUILD_VERSION=dev

# Labels
LABEL \
    io.hass.name="${BUILD_NAME}" \
    io.hass.description="${BUILD_DESCRIPTION}" \
    io.hass.arch="${BUILD_ARCH}" \
    io.hass.type="app" \
    io.hass.url="https://github.com/${BUILD_REPOSITORY}" \
    io.hass.version=${BUILD_VERSION} \
    org.opencontainers.image.title="${BUILD_NAME}" \
    org.opencontainers.image.description="${BUILD_DESCRIPTION}" \
    org.opencontainers.image.vendor="OpenNutrition Apps" \
    org.opencontainers.image.authors="Giuseppe Iannello <giuseppe.iannello@brokenloop.net>" \
    org.opencontainers.image.licenses="AGPL-3.0-or-later" \
    org.opencontainers.image.source="https://github.com/${BUILD_REPOSITORY}" \
    org.opencontainers.image.url="https://github.com/${BUILD_REPOSITORY}" \
    org.opencontainers.image.documentation="https://github.com/${BUILD_REPOSITORY}/blob/main/opennutrition/DOCS.md" \
    org.opencontainers.image.created=${BUILD_DATE} \
    org.opencontainers.image.revision=${BUILD_REF} \
    org.opencontainers.image.ref.name="${BUILD_VERSION}" \
    org.opencontainers.image.version=${BUILD_VERSION}
