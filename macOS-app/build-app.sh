#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$ROOT/macOS-app/build/GongwenOffice.app"
CONTENTS="$APP_DIR/Contents"
mkdir -p "$CONTENTS/MacOS"
swiftc -O -framework SwiftUI -framework AppKit \
  "$ROOT/macOS-app/Sources/GongwenOfficeApp.swift" \
  -o "$CONTENTS/MacOS/GongwenOffice"
cp "$ROOT/macOS-app/Info.plist" "$CONTENTS/Info.plist"
if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$APP_DIR" >/dev/null 2>&1 || true
fi
echo "Built: $APP_DIR"
echo "Open with: open \"$APP_DIR\""
