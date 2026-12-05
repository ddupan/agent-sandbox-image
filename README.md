# agent-sandbox-image

Browser sandbox for the personal agent (Hermes): Chromium on a TigerVNC display, with CDP for the
agent and noVNC for a human to watch or take over. It runs as an OpenSandbox sandbox in the `hermes`
tenant (homelab-infra `platform/sandbox-opensandbox`).

| port | what |
|---|---|
| 9223 | CDP. Headed Chromium binds CDP to 127.0.0.1 only and ignores `--remote-debugging-address`, so `socat` re-exposes it. |
| 6080 | noVNC (`/vnc.html`) via websockify. VNC itself listens on loopback with no password. |

Nothing in the image authenticates: both ports are meant to be reached only through the OpenSandbox
server proxy (`/v1/sandboxes/<id>/proxy/<port>`), which checks the tenant key. Do not publish them any
other way.

`start.sh` treats the sandbox as one unit: if Xvnc, Chromium, socat or websockify exits, the sandbox
stops rather than keep a half-working browser. Display size: `SANDBOX_GEOMETRY` (default `1440x900`).

`main` publishes `ghcr.io/ddupan/agent-sandbox:latest`; consumers pin it by digest.
