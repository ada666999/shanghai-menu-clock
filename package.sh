#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
./build.sh
mkdir -p dist
stage=$(mktemp -d "$PWD/build/package.XXXXXX")
trap 'rm -rf "$stage"' EXIT
ditto 'build/上海时间.app' "$stage/上海时间.app"
cp README.md LICENSE "$stage/"
archive='Shanghai-Menu-Clock-v1.0.0-macOS-arm64.zip'
ditto -c -k --sequesterRsrc "$stage" "dist/$archive"
(cd dist && shasum -a 256 "$archive" > SHA256SUMS.txt)
printf 'Packaged: dist/%s\n' "$archive"
