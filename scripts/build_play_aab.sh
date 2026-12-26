#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_ROOT"

if [[ ! -f "android/key.properties" ]]; then
  echo "Missing android/key.properties!"
  echo "Run ./scripts/create_release_keystore.sh first to generate your official upload keystore."
  exit 1
fi

echo "Running flutter analyze & flutter test..."
flutter analyze
flutter test

echo "Building signed Google Play App Bundle (.aab)..."
EXTRA_ARGS=()
if [[ -n "${SUPABASE_URL:-}" && -n "${SUPABASE_ANON_KEY:-}" ]]; then
  EXTRA_ARGS+=(
    "--dart-define=SUPABASE_URL=$SUPABASE_URL"
    "--dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
  )
fi

flutter build appbundle --release "${EXTRA_ARGS[@]}"
echo "Ready for Google Play upload:"
ls -lh build/app/outputs/bundle/release/app-release.aab
