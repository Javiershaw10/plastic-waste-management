#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL_PATH="$ROOT_DIR/ml/models/resnet50_open_set_best.pth"
MAPPING_PATH="$ROOT_DIR/ml/models/resnet50_open_set_classes.json"

MODEL_SIZE=0
if [ -f "$MODEL_PATH" ]; then
  MODEL_SIZE="$(wc -c < "$MODEL_PATH")"
fi

if [ "$MODEL_SIZE" -lt 10000000 ]; then
  if ! git lfs version >/dev/null 2>&1; then
    echo "Git LFS is required to fetch the open-set model." >&2
    exit 1
  fi
  if [ -z "${GITHUB_TOKEN:-}" ]; then
    echo "Set GITHUB_TOKEN in Vercel to a read-only GitHub token for this repository." >&2
    exit 1
  fi

  if [ -n "${VERCEL_GIT_REPO_OWNER:-}" ] && [ -n "${VERCEL_GIT_REPO_SLUG:-}" ]; then
    REPOSITORY_URL="https://github.com/${VERCEL_GIT_REPO_OWNER}/${VERCEL_GIT_REPO_SLUG}.git"
    git -C "$ROOT_DIR" config remote.origin.url "$REPOSITORY_URL"
  else
    REPOSITORY_URL="$(git -C "$ROOT_DIR" remote get-url origin 2>/dev/null || true)"
  fi

  if [ -z "$REPOSITORY_URL" ]; then
    echo "Unable to determine the GitHub repository URL for Git LFS." >&2
    exit 1
  fi

  git -C "$ROOT_DIR" config lfs.url "${REPOSITORY_URL%/}/info/lfs"
  ASKPASS_PATH="$(mktemp)"
  cat > "$ASKPASS_PATH" <<'EOF'
#!/bin/sh
case "$1" in
  *Username*) printf '%s\n' "${VERCEL_GIT_REPO_OWNER:-x-access-token}" ;;
  *Password*) printf '%s\n' "$GITHUB_TOKEN" ;;
  *) exit 1 ;;
esac
EOF
  chmod 700 "$ASKPASS_PATH"
  export GIT_ASKPASS="$ASKPASS_PATH"
  export GIT_TERMINAL_PROMPT=0
  trap 'rm -f "$ASKPASS_PATH"' EXIT
  if ! git -C "$ROOT_DIR" lfs pull \
    --include="ml/models/resnet50_open_set_best.pth"; then
    echo "GitHub rejected the Git LFS download. Verify GITHUB_TOKEN has read access to this repository and that the model LFS object was pushed (git lfs push origin main)." >&2
    exit 1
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
