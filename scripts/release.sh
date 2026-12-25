#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

APP=bloody_palette

arch=$(uname -m)
case "$arch" in
    x86_64|amd64)  target=x86_64-unknown-linux-gnu; short=linux-x64 ;;
    aarch64|arm64) target=aarch64-unknown-linux-gnu; short=linux-arm64 ;;
    *)             echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac

echo "Building $target..."
blood build --release --target "$short" -o "target/blood/$short/release/$APP" bloody_palette.main

pkg="$APP-$target"
mkdir -p release
rm -rf "release/$pkg"
mkdir "release/$pkg"
cp "target/blood/$short/release/$APP" "release/$pkg/$APP"
tar -czf "release/$pkg.tar.gz" -C release "$pkg"
rm -rf "release/$pkg"

echo ""
echo "Created release/$pkg.tar.gz"
echo "Upload it on github.com: Releases -> Draft a new release -> attach the tarball"
