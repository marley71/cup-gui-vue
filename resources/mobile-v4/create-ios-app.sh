#!/usr/bin/env bash
#
# Crea la cartella ios/ con i sorgenti nativi iOS (Capacitor).
# Non compila: l'archivio si fa dopo su Mac con Xcode.
#
# Uso (su macOS, dalla cartella mobile-v4):
#   ./create-ios-app.sh
#
# Requisiti sulla macchina dove gira lo script:
#   Xcode (command line tools) e CocoaPods
#     xcode-select --install
#     brew install cocoapods
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${ROOT_DIR}"

APPLE_DIR="${ROOT_DIR}/ios"
IOS_PACKAGE_VERSION="7.4.3"

echo "============================================================"
echo "  Sorgenti Apple in: ${APPLE_DIR}"
echo "============================================================"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Lo script va eseguito su macOS: Xcode e CocoaPods servono per generare il progetto." >&2
  exit 1
fi

command -v npm >/dev/null || { echo "npm non trovato" >&2; exit 1; }
command -v npx >/dev/null || { echo "npx non trovato" >&2; exit 1; }

if ! xcode-select -p >/dev/null 2>&1; then
  cat >&2 <<'EOF'
Xcode command line tools assenti.
  xcode-select --install
Poi rilancia ./create-ios-app.sh
EOF
  exit 1
fi

if ! command -v pod >/dev/null 2>&1; then
  cat >&2 <<'EOF'
CocoaPods assente. Su Mac:
  brew install cocoapods
oppure:
  sudo gem install cocoapods
Poi rilancia ./create-ios-app.sh
EOF
  exit 1
fi

if [[ ! -d "${ROOT_DIR}/node_modules/@capacitor/cli" || ! -d "${ROOT_DIR}/node_modules/@capacitor/ios" ]]; then
  echo "------------ npm install (@capacitor/ios@${IOS_PACKAGE_VERSION}) ---------------"
  npm install
  npm install "@capacitor/ios@${IOS_PACKAGE_VERSION}" --save
fi

echo ""
echo "------------ 1/2  build web (dist/) ---------------"
npm run build

if [[ ! -d "${ROOT_DIR}/dist" ]]; then
  echo "Build fallita: cartella dist/ assente" >&2
  exit 1
fi

echo ""
if [[ ! -d "${APPLE_DIR}/App" ]]; then
  echo "------------ 2/2  npx cap add ios (cartella ios/) ---------------"
  npx cap add ios
else
  echo "------------ 2/2  npx cap sync ios ---------------"
  echo "Cartella ios già presente: aggiorno i sorgenti web."
  npx cap sync ios
fi

WORKSPACE="${APPLE_DIR}/App/App.xcworkspace"
echo ""
echo "============================================================"
echo "  Sorgenti pronti in:"
echo "    ${APPLE_DIR}"
echo ""
echo "  Compilazione successiva su Mac con Xcode:"
echo "    open \"${WORKSPACE}\""
echo "    Product > Archive"
echo "============================================================"
