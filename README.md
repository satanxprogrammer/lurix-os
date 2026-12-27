# Lurix OS

Lurix OS is a lightweight, monochrome desktop image built on Ubuntu 26.04 (amd64).
The first milestone deliberately boots a standard XFCE session before any HexFace
customization. HexFace is an optional X11 session.

## Desktop image

Requirements: Docker Engine with the Compose plugin, and an amd64 host (or amd64
emulation).

```sh
docker compose build
docker compose up -d
```

Open **http://127.0.0.1:6080/vnc.html?autoconnect=true&resize=remote**.

The only published host port is `127.0.0.1:6080`. TigerVNC listens on the
container loopback interface; its raw VNC port is not published.

## Wallpaper

Put your image at `wallpaper/default.png` before building. The image build copies
it to `/usr/share/backgrounds/lurix/default.png` and XFCE selects it at session
startup. If the file is absent, XFCE uses a plain dark background.

## Optional HexFace session

The initial/default image does not install HexFace, so the XFCE base can be built
and tested independently. To add the exact upstream release package:

```sh
INSTALL_HEXFACE=1 docker compose build
SESSION=hexface docker compose up -d
```

The installer downloads the release's `SHA256SUMS` and the requested amd64
package, requires exactly one matching checksum entry, verifies it with
`sha256sum -c`, and only then installs the .deb. The HexFace session is started
with `/usr/lib/hexface/hexface-login x11`.

Return to XFCE with `SESSION=xfce docker compose up -d`.

## Configuration

- `SESSION=xfce` (default) or `SESSION=hexface`
- `VNC_GEOMETRY=1440x900` (default)

Only the noVNC web client is published. Do not change the Compose port mapping
to `0.0.0.0:6080:6080` if localhost-only access is required.

## Development status

- [x] Ubuntu 26.04 amd64 container definition
- [x] XFCE default X11 session
- [x] TigerVNC + noVNC, host-bound to loopback only
- [x] Monochrome XFCE defaults and optional `wallpaper/default.png`
- [x] Optional, checksum-gated HexFace release package install
- [ ] Build and run verification on an actual Docker host
- [ ] Monochrome HexFace theme built from the pinned HexFace source and its
      patched HexTk 0.6.0 (not HexTk 0.8.5)

See [the HexFace integration notes](docs/HEXFACE.md). Nothing in this repository
claims a successful local GUI boot until the image smoke test has passed.
