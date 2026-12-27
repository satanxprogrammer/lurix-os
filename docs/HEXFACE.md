# HexFace integration plan

Upstream project: [NullMagic2/Hexface](https://github.com/NullMagic2/Hexface)

The first desktop milestone intentionally leaves the XFCE base independent of
HexFace. The optional release-package path is pinned to:

- Release tag: `hexface-v0.5.0-30`
- Package: `hexface_0.5.0-30.ubuntu26.04_amd64.deb`
- Checksum source: the `SHA256SUMS` asset from that same release
- X11 launcher: `/usr/lib/hexface/hexface-login x11`

The installer rejects a missing, duplicate, or mismatched checksum entry. It
does not embed a guessed SHA-256 value in this repository.

## Deferred source-theme milestone

The monochrome HexFace theme is deliberately not implemented in this base
desktop commit. When that work begins:

1. Build from the source corresponding to `hexface-v0.5.0-30`.
2. Use the HexTk 0.6.0 revision patched for that HexFace release.
3. Do **not** silently substitute HexTk 0.8.5 or a newer API.
4. Preserve the upstream GNU Library General Public License v2 terms and
   retain clear attribution to NullMagic2.
5. Keep theme changes isolated from the working XFCE fallback session.

The Ubuntu image retains a copy of Ubuntu's LGPL-2.0 common license text at
`/usr/share/doc/lurix/third-party/LGPL-2.0.txt`. The HexFace .deb's own
copyright/license metadata remains installed with the package. Lurix's existing
top-level MIT license is not replaced by a third-party component license.
