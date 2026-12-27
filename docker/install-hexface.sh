#!/bin/sh
set -eu

OWNER=NullMagic2
REPO=Hexface
TAG=hexface-v0.5.0-30
DEB=hexface_0.5.0-30.ubuntu26.04_amd64.deb
BASE_URL="https://github.com/$OWNER/$REPO/releases/download/$TAG"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
cd "$tmp"

curl --fail --location --retry 3 --retry-delay 2 \
  "$BASE_URL/SHA256SUMS" -o SHA256SUMS
curl --fail --location --retry 3 --retry-delay 2 \
  "$BASE_URL/$DEB" -o "$DEB"

# Require exactly one checksum line for the exact requested package.
awk -v file="$DEB" '
  $2 == file || $2 == "*" file { print; count++ }
  END { if (count != 1) exit 1 }
' SHA256SUMS > selected-SHA256SUMS || {
  echo "SHA256SUMS does not contain exactly one entry for $DEB" >&2
  exit 1
}

sha256sum --check selected-SHA256SUMS
apt-get update
apt-get install -y --no-install-recommends "./$DEB"
rm -rf /var/lib/apt/lists/*
