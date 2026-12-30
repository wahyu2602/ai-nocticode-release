#!/usr/bin/env bash
#
# install.sh — Installer Nocticode CLI (macOS & Linux)
#
# Sumber binary dideteksi otomatis:
#   - Kalau ./dist/ ada (hasil build lokal)  → pakai binary dari ./dist (user dev).
#   - Kalau ./dist/ tidak ada                → unduh dari GitHub Releases (user pengguna).
#   - NOCTICODE_BIN bisa di-set untuk override path binary tertentu.
#
# Pemakaian:
#   ./install.sh                    # install interaktif
#   ./install.sh -y                 # install tanpa konfirmasi
#   ./install.sh --version=0.4.0    # versi release spesifik (hanya mode GitHub)
#   ./install.sh --prefix=/usr/local/bin
#   ./install.sh --skip-path        # jangan sentuh file rc shell
#   ./install.sh --uninstall        # hapus instalasi (dan opsional config/browser)
#
# Catatan:
#   - Windows (.exe) tidak didukung di sini — unduh binary-nya langsung.
#
set -euo pipefail

INSTALLER_VERSION="1.1.0"

# Repo sumber untuk mode GitHub (dipakai kalau ./dist tidak ada).
REPO="wahyu2602/ai-nocticode-release"
RELEASE_VERSION="latest"

# ---------------------------------------------------------------- warna ----
if [[ -t 1 ]]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'
  C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_RED=$'\033[31m'; C_CYAN=$'\033[36m'
else
  C_RESET=''; C_BOLD=''; C_GREEN=''; C_YELLOW=''; C_RED=''; C_CYAN=''
fi

info() { printf "${C_CYAN}%s${C_RESET}\n" "$*"; }
ok()   { printf "${C_GREEN}✓ %s${C_RESET}\n" "$*"; }
warn() { printf "${C_YELLOW}! %s${C_RESET}\n" "$*"; }
err()  { printf "${C_RED}✗ %s${C_RESET}\n" "$*" >&2; }
die()  { err "$*"; exit 1; }

# ------------------------------------------------------------- defaults ----
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${NOCTICODE_INSTALL_DIR:-$HOME/.local/bin}"
ASSUME_YES=0
SKIP_PATH=0
DO_UNINSTALL=0

usage() {
  cat <<EOF
Nocticode CLI installer v${INSTALLER_VERSION} (macOS & Linux)

Pemakaian:
  $0 [opsi]

Opsi:
  -h, --help             Tampilkan bantuan ini
  -y, --yes              Jalankan tanpa konfirmasi
      --version=X.Y.Z    Versi release (hanya mode GitHub; default: latest)
      --prefix=DIR       Lokasi install (default: ~/.local/bin)
      --skip-path        Jangan ubah file rc shell (PATH)
      --uninstall        Hapus instalasi (config/browser ditanya terpisah)

Env:
  NOCTICODE_BIN          Path ke binary (override deteksi ./dist/)
  NOCTICODE_VERSION      Sama seperti --version (default: latest)
  NOCTICODE_INSTALL_DIR  Sama seperti --prefix

Contoh:
  $0 -y
  $0 --version=0.4.0
  $0 --prefix=/usr/local/bin
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -y|--yes) ASSUME_YES=1; shift ;;
    --skip-path) SKIP_PATH=1; shift ;;
    --uninstall) DO_UNINSTALL=1; shift ;;
    --version=*) RELEASE_VERSION="${1#*=}"; shift ;;
    --version)
      [[ $# -ge 2 ]] || die "--version butuh nilai (contoh: --version=0.4.0)"
      RELEASE_VERSION="$2"; shift 2 ;;
    --prefix=*) INSTALL_DIR="${1#*=}"; shift ;;
    --prefix)
      [[ $# -ge 2 ]] || die "--prefix butuh nilai (contoh: --prefix=/usr/local/bin)"
      INSTALL_DIR="$2"; shift 2 ;;
    *) die "Argumen tidak dikenal: $1 (lihat --help)" ;;
  esac
done

# Nilai default env jika tidak lewat argumen.
[[ -n "${NOCTICODE_VERSION:-}" ]] && RELEASE_VERSION="$NOCTICODE_VERSION"

# ------------------------------------------------------------- helpers ----
confirm() {
  [[ $ASSUME_YES -eq 1 ]] && return 0
  local ans
  printf "${C_YELLOW}%s${C_RESET} [Y/n] " "$1"
  read -r ans
  [[ -z "$ans" || "$ans" =~ ^[Yy] ]]
}

detect_os() {
  case "$(uname -s)" in
    Darwin) OS="darwin" ;;
    Linux)  OS="linux" ;;
    MINGW*|MSYS*|CYGWIN*) OS="windows" ;;
    *) die "OS tidak didukung: $(uname -s)" ;;
  esac
}

detect_arch() {
  case "$(uname -m)" in
    arm64|aarch64) ARCH="arm64" ;;
    x86_64|amd64)  ARCH="x64" ;;
    *) die "Arsitektur tidak didukung: $(uname -m)" ;;
  esac
}

# Deteksi sumber binary: dist lokal (dev) vs GitHub (pengguna). Hasilnya:
#   SOURCE_MODE="dist"   → SRC_BIN berisi path binary lokal.
#   SOURCE_MODE="github" → unduh dari GitHub Releases pada install_to().
resolve_source() {
  BIN_NAME="nocticode-${OS}-${ARCH}"
  SOURCE_MODE="dist"
  if [[ -n "${NOCTICODE_BIN:-}" ]]; then
    SRC_BIN="$NOCTICODE_BIN"
  elif [[ -f "$SCRIPT_DIR/../dist/$BIN_NAME" ]]; then
    SRC_BIN="$SCRIPT_DIR/../dist/$BIN_NAME"
  else
    SRC_BIN=""
    SOURCE_MODE="github"
  fi

  if [[ "$SOURCE_MODE" == "dist" ]]; then
    [[ -f "$SRC_BIN" ]] || die "Binary tidak ada: $SRC_BIN"
  fi
}

release_base_url() {
  if [[ "$RELEASE_VERSION" == "latest" ]]; then
    printf 'https://github.com/%s/releases/latest/download' "$REPO"
  else
    printf 'https://github.com/%s/releases/download/v%s' "$REPO" "$RELEASE_VERSION"
  fi
}

download_binary() {
  local url="$1" dest="$2"
  info "Mengunduh $url" >&2
  if ! curl -fsSL "$url" -o "$dest"; then
    rm -f "$dest"
    die "Gagal mengunduh binary (versi '$RELEASE_VERSION' mungkin tidak tersedia)."
  fi
}

install_to() {
  local dir="$1" dest="$1/nocticode"
  mkdir -p "$dir" || die "Tidak bisa membuat direktori: $dir"

  if [[ "$SOURCE_MODE" == "github" ]]; then
    local base url
    base="$(release_base_url)"
    url="$base/$BIN_NAME"
    download_binary "$url" "$dest"
  else
    cp "$SRC_BIN" "$dest" || die "Gagal menyalin ke $dest (butuh permission? coba --prefix=~/.local/bin atau pakai sudo)."
  fi
  chmod +x "$dest"
  printf '%s' "$dest"
}

ensure_path() {
  local dir="$1"
  case ":$PATH:" in
    *":$dir:"*) ok "PATH sudah berisi $dir"; return 0 ;;
  esac
  [[ $SKIP_PATH -eq 1 ]] && { warn "PATH dilewati. Jalankan manual: export PATH=\"$dir:\$PATH\""; return 0; }

  local rc=""
  for f in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile"; do
    [[ -f "$f" ]] && { rc="$f"; break; }
  done
  [[ -z "$rc" ]] && rc="$HOME/.zshrc"

  if confirm "Tambah '$dir' ke PATH di $rc?"; then
    printf '\n# Nocticode\nexport PATH="%s:$PATH"\n' "$dir" >> "$rc"
    ok "PATH ditambahkan ke $rc (jalankan: source $rc)"
  else
    warn "PATH tidak diubah. Jalankan manual: export PATH=\"$dir:\$PATH\""
  fi
}

verify() {
  local dest="$1"
  [[ -x "$dest" ]] || die "File tidak executable: $dest"
  local size
  size="$(du -h "$dest" | cut -f1)"
  ok "Terinstal: $dest ($size)"
  info "Selesai! Jalankan: nocticode"
}

# Hapus executable Chromium yang di-install OLEH nocticode (selektif), berdasarkan
# browser-manifest.json. TIDAK menghapus folder cache ms-playwright secara blanket —
# cache itu shared & bisa dipakai project Playwright lain. Hanya path executable yang
# terdaftar di manifest yang dihapus. Semua entri manifest pasti source "nocticode"
# (hanya recordBrowserInstall() yang menulis), jadi tiap executablePath = punya nocticode.
uninstall_nocticode_browsers() {
  local manifest="$HOME/.nocticode/browser-manifest.json"
  [[ -f "$manifest" ]] || return 0  # tidak ada manifest → tidak ada browser nocticode

  local paths=()
  while IFS= read -r p; do
    [[ -n "$p" ]] && paths+=("$p")
  done < <(grep -o '"executablePath"[[:space:]]*:[[:space:]]*"[^"]*"' "$manifest" \
    | sed -E 's/.*"executablePath"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')

  [[ ${#paths[@]} -eq 0 ]] && { info "No nocticode-installed browsers in manifest. Skipping."; return 0; }

  info "Removing ${#paths[@]} nocticode-installed Chromium executable(s) from the shared Playwright cache..."
  for p in "${paths[@]}"; do
    if [[ -f "$p" || -L "$p" ]]; then
      rm -f "$p" && ok "Removed: $p"
    else
      warn "Not found: $p"
    fi
  done
}

uninstall_all() {
  local dest="$INSTALL_DIR/nocticode"
  if [[ -f "$dest" ]]; then
    rm -f "$dest" && ok "Menghapus: $dest"
  else
    warn "Tidak ditemukan: $dest"
  fi

  local cfg="$HOME/.nocticode"
  if [[ -d "$cfg" ]]; then
    local manifest="$cfg/browser-manifest.json"
    local msg="Hapus juga data config ~/.nocticode? (berisi config & riwayat chat kamu)"
    # Kalau manifest ada, user harus tau kalau clean sampai akar = Chromium milik nocticode ikut kehapus.
    if [[ -f "$manifest" ]]; then
      msg="Hapus juga data config ~/.nocticode? (berisi config, riwayat chat, & Chromium yang di-install nocticode — Chromium akan ikut dihapus)"
    fi
    if confirm "$msg"; then
      # Clean sampai akar: hapus browser nocticode (kalau ada) lalu seluruh ~/.nocticode.
      [[ -f "$manifest" ]] && uninstall_nocticode_browsers
      rm -rf "$cfg" && ok "Menghapus: $cfg"
    else
      info "~/.nocticode dibiarkan."
    fi
  fi
}

# ---------------------------------------------------------------- main ----
main() {
  if [[ $DO_UNINSTALL -eq 1 ]]; then
    uninstall_all
    exit 0
  fi

  printf "${C_BOLD}${C_CYAN}╭──────────────────────────────────────╮${C_RESET}\n"
  printf "${C_BOLD}${C_CYAN}│   Nocticode CLI Installer  v%s   │${C_RESET}\n" "$INSTALLER_VERSION"
  printf "${C_BOLD}${C_CYAN}╰──────────────────────────────────────╯${C_RESET}\n\n"

  detect_os
  if [[ "$OS" == "windows" ]]; then
    err "install.sh untuk macOS/Linux saja."
    info "Windows: unduh binary dari GitHub Releases / jalankan dist/nocticode-windows-x64.exe"
    exit 1
  fi
  detect_arch
  resolve_source

  info "Deteksi: OS=$OS · ARCH=$ARCH → $BIN_NAME"
  if [[ "$SOURCE_MODE" == "github" ]]; then
    info "Sumber binary: GitHub Releases (v${RELEASE_VERSION})"
  else
    info "Sumber binary: $SRC_BIN"
  fi

  if ! confirm "Install ke $INSTALL_DIR/nocticode?"; then
    printf "Lokasi install lain (mis. /usr/local/bin): "
    read -r custom_dir
    [[ -n "$custom_dir" ]] && INSTALL_DIR="$custom_dir"
  fi

  local dest
  dest="$(install_to "$INSTALL_DIR")"
  ensure_path "$INSTALL_DIR"
  verify "$dest"
}

main "$@"