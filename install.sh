#!/usr/bin/env bash
set -Eeuo pipefail

REPO_RAW="https://raw.githubusercontent.com/holobadan-beep/skycloud-pterodactyl-theme/main"
PANEL_DIR="${1:-/var/www/pterodactyl}"
NO_BUILD=0
[[ "${2:-}" == "--no-build" ]] && NO_BUILD=1

say() { printf '\033[1;34m[SkyCloud]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[SkyCloud ERROR]\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "Jalankan sebagai root: curl ... | sudo bash -s -- /var/www/pterodactyl"
command -v curl >/dev/null 2>&1 || die "curl belum terpasang."
command -v python3 >/dev/null 2>&1 || die "python3 belum terpasang."

PANEL_DIR="$(cd "$PANEL_DIR" 2>/dev/null && pwd)" || die "Direktori panel tidak ditemukan: $PANEL_DIR"
GLOBAL="$PANEL_DIR/resources/scripts/assets/css/GlobalStylesheet.ts"
PACKAGE="$PANEL_DIR/package.json"
[[ -f "$GLOBAL" && -f "$PACKAGE" ]] || die "Folder ini bukan source frontend Pterodactyl yang didukung: $PANEL_DIR"
grep -q '"name"[[:space:]]*:[[:space:]]*"pterodactyl-panel"' "$PACKAGE" || die "package.json tidak cocok dengan pterodactyl-panel. Batal demi keamanan."
grep -q 'createGlobalStyle' "$GLOBAL" || die "GlobalStylesheet.ts tidak cocok dengan struktur yang didukung. Tidak ada file yang diubah."

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="/root/skycloud-backup-$STAMP"
mkdir -p "$BACKUP"
cp -a "$GLOBAL" "$BACKUP/GlobalStylesheet.ts"
[[ ! -f "$PANEL_DIR/resources/scripts/assets/css/skycloud.css" ]] || cp -a "$PANEL_DIR/resources/scripts/assets/css/skycloud.css" "$BACKUP/skycloud.css"
[[ ! -f "$PANEL_DIR/public/assets/skycloud/skycloud-mark.svg" ]] || cp -a "$PANEL_DIR/public/assets/skycloud/skycloud-mark.svg" "$BACKUP/skycloud-mark.svg"
say "Backup dibuat di $BACKUP"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fetch() {
  curl -fL --retry 3 --connect-timeout 15 "$REPO_RAW/$1" -o "$2" || die "Gagal mengunduh $1"
}
fetch skycloud.css "$TMP/skycloud.css"
fetch assets/skycloud-mark.svg "$TMP/skycloud-mark.svg"

install -D -m 0644 "$TMP/skycloud.css" "$PANEL_DIR/resources/scripts/assets/css/skycloud.css"
install -D -m 0644 "$TMP/skycloud-mark.svg" "$PANEL_DIR/public/assets/skycloud/skycloud-mark.svg"

if ! grep -q "import './skycloud.css';" "$GLOBAL"; then
  python3 - "$GLOBAL" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
s = p.read_text()
anchor = "import font from '@fontsource-variable/ibm-plex-sans/files/ibm-plex-sans-latin-wght-normal.woff2';"
if anchor not in s:
    raise SystemExit("Import font anchor tidak ditemukan; file tidak diubah.")
s = s.replace(anchor, anchor + "\nimport './skycloud.css';", 1)
p.write_text(s)
PY
fi

say "File theme terpasang. Komponen React dan backend tidak diubah."
if [[ "$NO_BUILD" -eq 1 ]]; then
  say "Build dilewati (--no-build). Jalankan build:production setelah memeriksa dependensi."
  exit 0
fi

command -v node >/dev/null 2>&1 || die "Node.js tidak ditemukan. File sudah terpasang; install Node.js >=22 lalu build."
NODE_MAJOR="$(node -p 'Number(process.versions.node.split(".")[0])')"
(( NODE_MAJOR >= 22 )) || die "Node.js >=22 diperlukan (terdeteksi $(node -v)). File sudah terpasang."
command -v yarn >/dev/null 2>&1 || die "Yarn tidak ditemukan. File sudah terpasang; pasang Yarn lalu jalankan 'yarn run build:production' di $PANEL_DIR."
[[ -d "$PANEL_DIR/node_modules" ]] || die "node_modules tidak ditemukan. File sudah terpasang; jalankan instalasi dependency sesuai dokumentasi panel."
say "Membangun frontend production..."
cd "$PANEL_DIR"
yarn run build:production || die "Build gagal. Backup GlobalStylesheet.ts tersedia di $BACKUP; periksa output build sebelum rollback."
say "Selesai. Bersihkan cache browser lalu periksa login dan halaman panel."
