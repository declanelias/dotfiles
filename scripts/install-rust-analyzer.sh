#!/bin/sh
set -eu

version=2026-10-05
destination="$HOME/.local/bin/rust-analyzer-$version"
if [ -x "$destination" ]; then
    exit 0
fi
if [ "$(uname -s):$(uname -m)" != Darwin:arm64 ]; then
    echo "The pinned rust-analyzer archive currently supports Apple Silicon Macs." >&2
    exit 1
fi

archive=$(mktemp)
binary=$(mktemp)
trap 'rm -f "$archive" "$binary"' EXIT
curl -fsSL "https://github.com/rust-lang/rust-analyzer/releases/download/$version/rust-analyzer-aarch64-apple-darwin.gz" -o "$archive"
expected=64d3f6b8aacd94a93a03298d7988dfa0c747f8a4fcc539a4e59d9c9f920ca62f
actual=$(LC_ALL=C /usr/bin/shasum -a 256 "$archive" | cut -d ' ' -f 1)
if [ "$actual" != "$expected" ]; then
    echo "rust-analyzer archive checksum does not match the pinned release." >&2
    exit 1
fi
gzip -dc "$archive" > "$binary"
mkdir -p "$HOME/.local/bin"
install -m 755 "$binary" "$destination"
