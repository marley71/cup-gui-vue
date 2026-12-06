#!/usr/bin/env bash
#
# Crea i sorgenti nativi iOS (Capacitor) nella cartella indicata da
# capacitor.config.ts (ios.path, default ios/).
# Non compila: l'archivio si fa dopo su Mac con Xcode.
#
# Uso (su macOS, dalla cartella mobile-v4):
#   ./create-ios-app.sh
#
# Requisiti sulla macchina dove gira lo script:
#   Node.js >= 20 (Capacitor CLI 7). Se la shell è più vecchia, lo script
#   usa l'installazione nvm più recente che soddisfa il requisito.
#   Xcode (command line tools) e CocoaPods
#     xcode-select --install
#     brew install cocoapods
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${ROOT_DIR}"

node_version_key() {
  local ver="$1" maj min pat
  IFS=. read -r maj min pat <<<"${ver}"
  maj="${maj%%[^0-9]*}"
  min="${min%%[^0-9]*}"
  pat="${pat%%[^0-9]*}"
  echo $(( maj * 1000000 + min * 1000 + pat ))
}

# Capacitor CLI 7 rifiuta Node < 20. Preferisce il node già nel PATH se basta,
# altrimenti l'installazione nvm (o Homebrew) più recente >= 20.
ensure_node_for_capacitor() {
  local current_version="assente"
  local current_key=0
  if command -v node >/dev/null 2>&1; then
    current_version="$(node -v)"
    current_key="$(node_version_key "${current_version#v}")"
  fi
  if [[ "${current_key}" -ge 20000000 ]]; then
    return 0
  fi

  local best_bin="" best_key=0
  local dir bin ver key
  shopt -s nullglob
  for dir in "${HOME}/.nvm/versions/node"/v*; do
    bin="${dir}/bin/node"
    [[ -x "${bin}" ]] || continue
    ver="$("${bin}" -p 'process.versions.node')"
    key="$(node_version_key "${ver}")"
    if [[ "${key}" -ge 20000000 && "${key}" -gt "${best_key}" ]]; then
      best_key="${key}"
      best_bin="${dir}/bin"
    fi
  done
  shopt -u nullglob

  local extra
  for extra in /opt/homebrew/bin/node /usr/local/bin/node; do
    [[ -x "${extra}" ]] || continue
    ver="$("${extra}" -p 'process.versions.node')"
    key="$(node_version_key "${ver}")"
    if [[ "${key}" -ge 20000000 && "${key}" -gt "${best_key}" ]]; then
      best_key="${key}"
      best_bin="$(dirname "${extra}")"
    fi
  done

  if [[ -n "${best_bin}" ]]; then
    export PATH="${best_bin}:${PATH}"
    hash -r
    echo "Node ${current_version} non basta per Capacitor (serve >= 20)."
    echo "Uso $(node -v) da ${best_bin}/node"
    return 0
  fi

  cat >&2 <<EOF
Capacitor CLI richiede Node.js >= 20.
Versione attuale: ${current_version}

  nvm install 20
  nvm use 20

Poi rilancia ./create-ios-app.sh
EOF
  exit 1
}

ensure_node_for_capacitor

# capacitor.config.ts può spostare la piattaforma (qui: ios.path = 'apple').
IOS_REL="ios"
if [[ -f "${ROOT_DIR}/capacitor.config.ts" ]]; then
  parsed_ios="$(awk '
    $0 ~ /ios:[[:space:]]*\{/ { in_ios = 1 }
    in_ios && $0 ~ /path:/ {
      if (match($0, /['\''"][^'\''"]+['\''"]/)) {
        print substr($0, RSTART + 1, RLENGTH - 2)
        exit
      }
    }
    in_ios && $0 ~ /^[[:space:]]*}/ { exit }
  ' "${ROOT_DIR}/capacitor.config.ts")"
  if [[ -n "${parsed_ios}" ]]; then
    IOS_REL="${parsed_ios}"
  fi
fi
APPLE_DIR="${ROOT_DIR}/${IOS_REL}"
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
  echo "------------ 2/2  npx cap add ios (cartella ${IOS_REL}/) ---------------"
  npx cap add ios
else
  echo "------------ 2/2  npx cap sync ios ---------------"
  echo "Cartella ${IOS_REL} già presente: aggiorno i sorgenti web."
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
