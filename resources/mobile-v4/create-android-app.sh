#!/usr/bin/env bash
#
# Crea la cartella android/ con i sorgenti nativi (Capacitor).
# Non compila l'APK: la build si fa dopo con Android Studio o ./compile-android.sh.
#
# Uso (dalla cartella mobile-v4):
#   ./create-android.sh
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${ROOT_DIR}"

ANDROID_DIR="${ROOT_DIR}/android"

echo "============================================================"
echo "  Sorgenti Android in: ${ANDROID_DIR}"
echo "============================================================"

command -v npm >/dev/null || { echo "npm non trovato" >&2; exit 1; }
command -v npx >/dev/null || { echo "npx non trovato" >&2; exit 1; }

if [[ ! -d "${ROOT_DIR}/node_modules/@capacitor/cli" ]]; then
  echo "------------ npm install ---------------"
  npm install
fi

echo ""
echo "------------ 1/2  build web (dist/) ---------------"
npm run build

if [[ ! -d "${ROOT_DIR}/dist" ]]; then
  echo "Build fallita: cartella dist/ assente" >&2
  exit 1
fi

echo ""
if [[ ! -d "${ANDROID_DIR}/app" ]]; then
  echo "------------ 2/2  npx cap add android ---------------"
  npx cap add android
else
  echo "------------ 2/2  npx cap sync android ---------------"
  echo "Cartella android già presente: aggiorno i sorgenti web."
  npx cap sync android
fi

echo ""
echo "============================================================"
echo "  Sorgenti pronti in:"
echo "    ${ANDROID_DIR}"
echo ""
echo "  Compilazione successiva con Android Studio:"
echo "    apri la cartella android/ (quella con build.gradle)"
echo ""
echo "  Oppure da terminale, quando l'SDK è installato:"
echo "    ./compile-android.sh"
echo "============================================================"
