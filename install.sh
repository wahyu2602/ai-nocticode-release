#!/usr/bin/env bash
#
# install.sh — Installer Nocticode CLI (macOS & Linux)
#
# Mengunduh binary Nocticode dari GitHub Releases ke lokasi yang bisa
# dijalankan dari mana saja, mendeteksi OS/arsitektur secara otomatis,
# dan menyiapkan PATH bila perlu.
#
# Pemakaian:
#   ./install.sh                    # install versi terbaru (latest)
#   ./install.sh --version=0.2.0    # install versi spesifik
#   ./install.sh -y                 # install tanpa konfirmasi
#   ./install.sh --prefix=/usr/local/bin
#   ./install.sh --skip-path        # jangan sentuh file rc shell
#   ./install.sh --uninstall        # hapus instalasi (dan opsional config)
#
# Catatan:
#   - Binary diambil dari GitHub Releases (repo: wahyu2602/ai-nocticode-release).
#   - Windows (.exe) tidak didukung di sini — unduh binary-nya langsung.
#
set -euo pipefail

REPO="wahyu2602/ai-nocticode-release"
INSTALLER_VERSION="0.3.0"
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
      --version=X.Y.Z    Versi release yang diinstall (default: latest)
      --prefix=DIR       Lokasi install (default: ~/.local/bin)
      --skip-path        Jangan ubah file rc shell (PATH)
      --uninstall        Hapus instalasi (config ditanya terpisah)

Env:
  NOCTICODE_VERSION      Sama seperti --version (default: latest)
  NOCTICODE_INSTALL_DIR  Sama seperti --prefix

Contoh:
  $0 -y
  $0 --version=0.2.0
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
      [[ $# -ge 2 ]] || die "--version butuh nilai (contoh: --version=0.2.0)"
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

  local base url
  base="$(release_base_url)"
  url="$base/nocticode-${OS}-${ARCH}"

  download_binary "$url" "$dest"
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

uninstall_all() {
  local dest="$INSTALL_DIR/nocticode"
  if [[ -f "$dest" ]]; then
    rm -f "$dest" && ok "Menghapus: $dest"
  else
    warn "Tidak ditemukan: $dest"
  fi

  local cfg="$HOME/.nocticode"
  if [[ -d "$cfg" ]]; then
    if confirm "Hapus juga data config ~/.nocticode? (berisi config & riwayat chat kamu)"; then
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
    info "Windows: unduh dist/nocticode-windows-x64.exe dari GitHub Releases"
    exit 1
  fi
  detect_arch

  info "Deteksi: OS=$OS · ARCH=$ARCH → nocticode-${OS}-${ARCH}"
  info "Versi release: $RELEASE_VERSION"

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