#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter was not found in PATH. Run flutter --version first." >&2
  exit 1
fi
echo "Generating web and Android platform files..."
flutter create . --platforms=web,android --org com.pocketledger --project-name pocket_ledger
flutter pub get
echo "Setup complete. Starting PocketLedger in Chrome..."
flutter run -d chrome
