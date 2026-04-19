#!/usr/bin/env bash
# Build and upload the Mopssys storefront theme to Bluehost via FTPS.
# Credentials come from ../.env (see .env.example).
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root_dir="$(cd "${script_dir}/.." && pwd)"
cd "${root_dir}"

if [[ ! -f .env ]]; then
  echo "Missing .env file. Copy .env.example to .env and fill in credentials." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1091
source .env
set +a

: "${FTP_HOST:?FTP_HOST required}"
: "${FTP_USER:?FTP_USER required}"
: "${FTP_PASS:?FTP_PASS required}"
: "${REMOTE_PATH:?REMOTE_PATH required}"
FTP_PORT="${FTP_PORT:-21}"

if ! command -v lftp >/dev/null 2>&1; then
  echo "lftp not installed. Install with: brew install lftp  (macOS)  or  apt install lftp  (Debian/Ubuntu)." >&2
  exit 1
fi

echo "==> Building CSS + JS..."
npm run build

echo "==> Uploading to ${FTP_HOST}${REMOTE_PATH}..."
lftp -u "${FTP_USER},${FTP_PASS}" -p "${FTP_PORT}" "ftps://${FTP_HOST}" <<EOF
set ftp:ssl-force true
set ssl:verify-certificate no
set mirror:parallel-transfer-count 4
mirror -R --delete --verbose \
  catalog/view/theme/mopssys/ \
  ${REMOTE_PATH}/catalog/view/theme/mopssys/
mirror -R --verbose \
  image/catalog/mopssys/ \
  ${REMOTE_PATH}/image/catalog/mopssys/
bye
EOF

echo "==> Done."
echo "   If OCMod XML changed, upload it from OpenCart admin:"
echo "   Extensions -> Modifications -> Upload ocmod/mopssys-theme.ocmod.xml -> Refresh"
