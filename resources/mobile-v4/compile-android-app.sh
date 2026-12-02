#!/usr/bin/env bash
#
# Build dell'app Ionic/Capacitor e generazione APK Android.
#
# Uso:
#   ./compile-android.sh              # APK debug (default)
#   ./compile-android.sh release      # APK release (unsigned se non c'è keystore)
#   BUILD_TYPE=release ./compile-android.sh
#
# Requisiti: Android SDK (ANDROID_HOME).
#   - Sul Mac (se hai Android Studio): di solito già in ~/Library/Android/sdk
#   - In Vagrant/Linux senza SDK: ./setup-android-sdk.sh  poi  ./compile-android.sh
#
# Output:
#   ./releases/mobile-v4-<version>-<debug|release>.apk
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${ROOT_DIR}"

BUILD_TYPE="${1:-${BUILD_TYPE:-debug}}"
case "${BUILD_TYPE}" in
  debug|release) ;;
  *)
    echo "BUILD_TYPE non valido: '${BUILD_TYPE}' (usa debug|release)" >&2
    exit 1
    ;;
esac

APP_NAME="$(node -p "require('./package.json').name" 2>/dev/null || echo 'mobile-v4')"
APP_VERSION="$(node -p "require('./package.json').version" 2>/dev/null || echo '0.0.0')"
RELEASES_DIR="${ROOT_DIR}/releases"
ANDROID_DIR="${ROOT_DIR}/android"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
APK_NAME="${APP_NAME}-${APP_VERSION}-${BUILD_TYPE}-${TIMESTAMP}.apk"

echo "============================================================"
echo "  ${APP_NAME} v${APP_VERSION} — build Android APK (${BUILD_TYPE})"
echo "============================================================"

# --- requisiti ---
command -v npm >/dev/null || { echo "npm non trovato" >&2; exit 1; }
command -v java >/dev/null || { echo "java non trovato (serve JDK 21+ per Capacitor 7 / AGP)" >&2; exit 1; }
command -v npx >/dev/null || { echo "npx non trovato" >&2; exit 1; }

# Capacitor 7 genera sourceCompatibility JavaVersion.VERSION_21
require_java_21() {
  local ver major
  ver="$(java -version 2>&1 | head -1 || true)"
  # es. openjdk version "21.0.11"  oppure  java version "17.0.2"
  major="$(echo "${ver}" | sed -n 's/.*version "\([0-9][0-9]*\).*/\1/p')"
  if [[ -z "${major}" || "${major}" -lt 21 ]]; then
    cat >&2 <<EOF
Java ${major:-?} rilevato (${ver}).
Capacitor 7 richiede JDK 21+ (errore tipico: "invalid source release: 21").

In Vagrant/Ubuntu:
  sudo apt-get update
  sudo apt-get install -y openjdk-21-jdk
  sudo update-alternatives --config java   # seleziona java-21
  export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64

Poi rilancia ./compile-android.sh
EOF
    exit 1
  fi
  echo "  Java OK: ${ver}"
}

# Preferisci JAVA_HOME 21 se presente ma non attivo
if [[ -z "${JAVA_HOME:-}" ]]; then
  for candidate in \
    /usr/lib/jvm/java-21-openjdk-amd64 \
    /usr/lib/jvm/java-21-openjdk \
    /Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home \
    /Library/Java/JavaVirtualMachines/jdk-21.jdk/Contents/Home
  do
    if [[ -x "${candidate}/bin/java" ]]; then
      export JAVA_HOME="${candidate}"
      export PATH="${JAVA_HOME}/bin:${PATH}"
      echo "  JAVA_HOME=${JAVA_HOME}"
      break
    fi
  done
fi

require_java_21

# --- Android SDK (local.properties è machine-specific; in Vagrant non vale il path del Mac) ---
resolve_android_sdk() {
  local candidates=()
  [[ -n "${ANDROID_HOME:-}" ]] && candidates+=("${ANDROID_HOME}")
  [[ -n "${ANDROID_SDK_ROOT:-}" ]] && candidates+=("${ANDROID_SDK_ROOT}")
  candidates+=(
    "${HOME}/Android/Sdk"
    "${HOME}/Library/Android/sdk"
    "/usr/lib/android-sdk"
    "/opt/android-sdk"
    "/opt/android-sdk-linux"
  )

  local c
  for c in "${candidates[@]}"; do
    if [[ -d "${c}" && ( -d "${c}/platform-tools" || -d "${c}/platforms" || -d "${c}/cmdline-tools" ) ]]; then
      echo "${c}"
      return 0
    fi
  done
  return 1
}

escape_sdk_dir_for_properties() {
  # Gradle local.properties: escape backslashes and spaces
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/ /\\ /g'
}

write_local_properties() {
  local sdk_dir="$1"
  local props="${ANDROID_DIR}/local.properties"
  local escaped
  escaped="$(escape_sdk_dir_for_properties "${sdk_dir}")"
  cat > "${props}" <<EOF
## Generato da compile-android.sh — non committare (machine-specific)
sdk.dir=${escaped}
EOF
  echo "  local.properties -> sdk.dir=${sdk_dir}"
}

# --- 1. build web (Vite) ---
echo ""
echo "------------ 1/4  npm run build (webDir=dist) ---------------"
npm run build

if [[ ! -d "${ROOT_DIR}/dist" ]]; then
  echo "Build fallita: cartella dist/ assente" >&2
  exit 1
fi

# --- 2. piattaforma Android + sync Capacitor ---
echo ""
echo "------------ 2/4  Capacitor sync android ---------------"
if [[ ! -d "${ANDROID_DIR}" ]]; then
  echo "Piattaforma android assente: eseguo 'npx cap add android'"
  npx cap add android
fi

npx cap sync android

# --- 3. SDK location ---
echo ""
echo "------------ 3/4  Android SDK (local.properties) ---------------"
SDK_DIR=""
if ! SDK_DIR="$(resolve_android_sdk)"; then
  cat >&2 <<'EOF'
SDK Android non trovato.

Opzione A — build sul Mac (se hai Android Studio / SDK):
  cd resources/mobile-v4
  export ANDROID_HOME="$HOME/Library/Android/sdk"
  ./compile-android.sh

Opzione B — installa l'SDK in Vagrant, poi build:
  cd resources/mobile-v4
  ./setup-android-sdk.sh
  source ~/.bashrc
  ./compile-android.sh
EOF
  exit 1
fi

export ANDROID_HOME="${SDK_DIR}"
export ANDROID_SDK_ROOT="${SDK_DIR}"
write_local_properties "${SDK_DIR}"

# --- 4. Gradle assemble ---
echo ""
if [[ "${BUILD_TYPE}" == "debug" ]]; then
  GRADLE_TASK="assembleDebug"
else
  GRADLE_TASK="assembleRelease"
fi

echo "------------ 4/4  Gradle ${GRADLE_TASK} ---------------"
cd "${ANDROID_DIR}"

if [[ ! -x ./gradlew ]]; then
  chmod +x ./gradlew
fi

./gradlew "${GRADLE_TASK}" --quiet

if [[ "${BUILD_TYPE}" == "debug" ]]; then
  APK_SRC="${ANDROID_DIR}/app/build/outputs/apk/debug/app-debug.apk"
else
  APK_SRC="${ANDROID_DIR}/app/build/outputs/apk/release/app-release-unsigned.apk"
  if [[ ! -f "${APK_SRC}" ]]; then
    # con signingConfig configurato Gradle produce app-release.apk
    APK_SRC="${ANDROID_DIR}/app/build/outputs/apk/release/app-release.apk"
  fi
fi

if [[ ! -f "${APK_SRC}" ]]; then
  echo "APK non trovato dopo il build. Cercati path standard sotto app/build/outputs/apk/" >&2
  find "${ANDROID_DIR}/app/build/outputs/apk" -name '*.apk' 2>/dev/null || true
  exit 1
fi

mkdir -p "${RELEASES_DIR}"
APK_DEST="${RELEASES_DIR}/${APK_NAME}"
cp -f "${APK_SRC}" "${APK_DEST}"

# symlink "ultimo" per comodità
LATEST_LINK="${RELEASES_DIR}/${APP_NAME}-${BUILD_TYPE}-latest.apk"
ln -sfn "${APK_NAME}" "${LATEST_LINK}"

echo ""
echo "============================================================"
echo "  APK pronto:"
echo "    ${APK_DEST}"
echo "    ${LATEST_LINK} -> ${APK_NAME}"
echo "============================================================"
ls -lh "${APK_DEST}"
