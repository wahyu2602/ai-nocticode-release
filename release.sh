#!/usr/bin/env bash
#
# release.sh — Otomatis publish GitHub Release untuk AI Nocticode.
#
# Alur:
#   1. Pastikan biner sudah ada di folder bin/ (4 platform).
#   2. Regenerate SHA256SUMS dari biner di bin/ (hash selalu sinkron).
#   3. Buat release di GitHub + attach 4 biner dan SHA256SUMS.
#
# Usage:
#   ./release.sh <version> [--notes "teks"]   contoh: ./release.sh 0.4.0
#   ./release.sh <version> --draft            contoh: ./release.sh 0.4.0 --draft
#
# Env opsional:
#   GH_REPO   nama repo (default: wahyu2602/ai-nocticode-release)

set -euo pipefail

REPO="${GH_REPO:-wahyu2602/ai-nocticode-release}"
VERSION="${1:-}"
shift || true

if [[ -z "$VERSION" ]]; then
  echo "❌ Usage: $0 <version> [--notes \"...\"] [--draft]" >&2
  exit 1
fi

# --- Pastikan 4 biner ada di bin/ -----------------------------------------
BIN_DIR="bin"
BINARIES=(
  "nocticode-darwin-x64"
  "nocticode-darwin-arm64"
  "nocticode-linux-x64"
  "nocticode-windows-x64.exe"
)

missing=0
for b in "${BINARIES[@]}"; do
  if [[ ! -f "$BIN_DIR/$b" ]]; then
    echo "❌ Biner tidak ditemukan: $BIN_DIR/$b" >&2
    missing=1
  fi
done
if [[ $missing -eq 1 ]]; then
  echo "❌ Build dulu & salin ke $BIN_DIR/ sebelum release." >&2
  exit 1
fi

# --- Regenerate SHA256SUMS -------------------------------------------------
echo "🔐 Regenerating SHA256SUMS..."
if command -v sha256sum >/dev/null 2>&1; then
  sha256sum "${BINARIES[@]/#/$BIN_DIR/}" > SHA256SUMS
else
  # macOS fallback
  (cd "$BIN_DIR" && shasum -a 256 "${BINARIES[@]}") > SHA256SUMS
fi
cat SHA256SUMS

# --- Parse opsi tambahan ----------------------------------------------------
TAG="v${VERSION#v}"
DRAFT_FLAG=""
NOTES=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --draft) DRAFT_FLAG="--draft" ;;
    --notes) NOTES="${2:-}"; shift ;;
    *) echo "⚠️ Opsi tidak dikenal: $1 (diabaikan)" >&2 ;;
  esac
  shift
done

# --- Buat release -----------------------------------------------------------
echo "🚀 Creating release $TAG on $REPO ..."
ASSETS=( "${BINARIES[@]/#/$BIN_DIR/}" SHA256SUMS )
# shellcheck disable=SC2086
gh release create "$TAG" \
  ${DRAFT_FLAG} \
  --repo "$REPO" \
  --title "$TAG" \
  --notes "${NOTES:-Release $TAG dari AI Nocticode}" \
  "${ASSETS[@]}"

echo "✅ Release $TAG berhasil dipublish: https://github.com/$REPO/releases/tag/$TAG"