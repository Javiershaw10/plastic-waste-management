#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
FLUTTER_SDK_DIR="$HOME/flutter-$FLUTTER_VERSION"

if [ ! -x "$FLUTTER_SDK_DIR/bin/flutter" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$FLUTTER_SDK_DIR"
fi

export PATH="$FLUTTER_SDK_DIR/bin:$PATH"

if [ -z "${API_BASE_URL:-}" ]; then
  echo "Set API_BASE_URL to the deployed backend URL in Vercel." >&2
  exit 1
fi

flutter config --no-analytics
cd "$ROOT_DIR/mobile"
flutter pub get
flutter build web --release --dart-define="API_BASE_URL=${API_BASE_URL}"
