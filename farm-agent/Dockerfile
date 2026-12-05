# https://developers.home-assistant.io/docs/apps/configuration/#app-dockerfile
#
# Fork: Home Assistant app for farm-agent (github.com/grengojbo/farm). The agent binary comes
# from the published multi-arch image ghcr.io/grengojbo/farm-agent:<version> (static Go binary,
# distroless, no shell); this image adds the HA base (Alpine + s6-overlay v3 + bashio) so the run
# script can turn the app options into the agent's environment.
#
# AGENT_VERSION has NO default - injected at build time via --build-arg from
# farm-agent/config.yaml (version:). config.yaml is the single source of truth.
ARG AGENT_VERSION
FROM ghcr.io/grengojbo/farm-agent:${AGENT_VERSION} AS agent

FROM ghcr.io/home-assistant/base:3.24

ARG AGENT_VERSION
ARG BUILD_ARCH

LABEL org.opencontainers.image.title="Home Assistant App: Farm Agent"
LABEL org.opencontainers.image.description="LAN agent of the Farm print-farm service for BamBuddy"
LABEL org.opencontainers.image.source="https://github.com/grengojbo/homeassistant-app-bambuddy"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.base.name="ghcr.io/grengojbo/farm-agent:${AGENT_VERSION}"

# Supervisor metadata (required when not using the HA builder).
LABEL io.hass.version="${AGENT_VERSION}"
LABEL io.hass.type="app"
LABEL io.hass.arch="${BUILD_ARCH}"

COPY --from=agent /farm-agent /usr/bin/farm-agent

# s6 service definition (run + finish), copied executable in one step.
COPY --chmod=755 rootfs/etc/services.d/farm-agent /etc/services.d/farm-agent

# The HA base image already uses s6's /init; stated here so the app does not depend on it.
ENTRYPOINT ["/init"]
CMD []
