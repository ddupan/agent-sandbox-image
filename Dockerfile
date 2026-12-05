# Browser sandbox for the personal agent (Hermes), run as an OpenSandbox sandbox in the `hermes`
# tenant (homelab-infra platform/sandbox-opensandbox). Clients only reach it through the OpenSandbox
# server proxy, which checks the tenant key; nothing here authenticates on its own.
FROM docker.io/library/debian:13-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
LABEL org.opencontainers.image.source=https://github.com/ddupan/agent-sandbox-image

# fonts-noto-cjk: without it Chinese/Japanese pages render as boxes, which breaks both the human view
# and the agent's screenshots.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates chromium tigervnc-standalone-server x11-utils \
      novnc websockify socat tini fonts-noto-cjk fonts-noto-color-emoji; \
    rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid 1000 --user-group agent \
    && mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix

COPY --chmod=0755 start.sh /usr/local/bin/start-sandbox

USER agent
WORKDIR /home/agent
# 9223: CDP (forwarded), 6080: noVNC over websockify. See start.sh for why CDP is forwarded.
EXPOSE 9223 6080
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/start-sandbox"]
