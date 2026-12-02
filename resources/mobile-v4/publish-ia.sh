#!/usr/bin/env bash
#
# Compilazione della webapp Ionic/Vite.
#
# Uso:
#   ./publish.sh
#
# Output:
#   ./dist/                                         # file da pubblicare sul server
#   ./releases/mobile-v4-<version>-<timestamp>.tar.gz
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${ROOT_DIR}"

APP_NAME="$(node -p "require('./package.json').name" 2>/dev/null || echo 'mobile-v4')"
APP_VERSION="$(node -p "require('./package.json').version" 2>/dev/null || echo '0.0.0')"
RELEASES_DIR="${ROOT_DIR}/releases"
DIST_DIR="${ROOT_DIR}/dist"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
ARCHIVE_NAME="${APP_NAME}-${APP_VERSION}-${TIMESTAMP}.tar.gz"

echo "============================================================"
echo "  ${APP_NAME} v${APP_VERSION} — build webapp"
echo "============================================================"

command -v npm >/dev/null || { echo "npm non trovato" >&2; exit 1; }
command -v tar >/dev/null || { echo "tar non trovato" >&2; exit 1; }

if [[ ! -d "${ROOT_DIR}/node_modules/vite" ]]; then
  echo ""
  echo "------------ npm install ---------------"
  npm install
fi

echo ""
echo "------------ npm run build (produzione, output dist/) ---------------"
npm run build

if [[ ! -f "${DIST_DIR}/index.html" ]]; then
  echo "Build fallita: ${DIST_DIR}/index.html assente" >&2
  exit 1
fi

mkdir -p "${RELEASES_DIR}"
ARCHIVE_PATH="${RELEASES_DIR}/${ARCHIVE_NAME}"

echo ""
echo "------------ archivio release ---------------"
tar -czf "${ARCHIVE_PATH}" -C "${DIST_DIR}" .

LATEST_LINK="${RELEASES_DIR}/${APP_NAME}-latest.tar.gz"
ln -sfn "${ARCHIVE_NAME}" "${LATEST_LINK}"

echo ""
echo "============================================================"
echo "  Webapp pronta:"
echo "    ${DIST_DIR}"
echo "    ${ARCHIVE_PATH}"
echo "    ${LATEST_LINK} -> ${ARCHIVE_NAME}"
echo ""
echo "  Pubblica il contenuto di dist/ come document root,"
echo "  oppure estrai l'archivio sul server."
echo "============================================================"
ls -lh "${ARCHIVE_PATH}"
