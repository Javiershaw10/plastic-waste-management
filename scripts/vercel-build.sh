#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL_PATH="$ROOT_DIR/ml/models/resnet50_open_set_best.pth"
MAPPING_PATH="$ROOT_DIR/ml/models/resnet50_open_set_classes.json"

if git lfs version >/dev/null 2>&1; then
  if [ -n "${VERCEL_GIT_REPO_OWNER:-}" ] && [ -n "${VERCEL_GIT_REPO_SLUG:-}" ]; then
    REPOSITORY_URL="https://github.com/${VERCEL_GIT_REPO_OWNER}/${VERCEL_GIT_REPO_SLUG}.git"
    git -C "$ROOT_DIR" config remote.origin.url "$REPOSITORY_URL"
  else
    REPOSITORY_URL="$(git -C "$ROOT_DIR" remote get-url origin 2>/dev/null || true)"
  fi

  if [ -n "$REPOSITORY_URL" ]; then
    git -C "$ROOT_DIR" config lfs.url "${REPOSITORY_URL%/}/info/lfs"
    git -C "$ROOT_DIR" lfs pull \
      --include="ml/models/resnet50_open_set_best.pth"
  fi
fi

if [ ! -f "$MODEL_PATH" ] || [ "$(wc -c < "$MODEL_PATH")" -lt 10000000 ]; then
  echo "Open-set model is missing or still a Git LFS pointer: $MODEL_PATH" >&2
  exit 1
fi
if [ ! -f "$MAPPING_PATH" ]; then
  echo "Open-set class mapping is missing: $MAPPING_PATH" >&2
  exit 1
fi

if ! command -v flutter >/dev/null 2>&1; then
  FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
  FLUTTER_DIR="$HOME/flutter-$FLUTTER_VERSION"
  if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
    git clone --depth 1 --branch "$FLUTTER_VERSION" \
      https://github.com/flutter/flutter.git "$FLUTTER_DIR"
  fi
  export PATH="$FLUTTER_DIR/bin:$PATH"
fi

if [ -z "${API_BASE_URL:-}" ]; then
  if [ -z "${VERCEL_URL:-}" ]; then
    echo "Set API_BASE_URL or run this build in a Vercel environment." >&2
    exit 1
  fi
  API_BASE_URL="https://${VERCEL_URL}"
fi

flutter config --no-analytics
cd "$ROOT_DIR/mobile"
flutter pub get
flutter build web --release --dart-define="API_BASE_URL=${API_BASE_URL}"
