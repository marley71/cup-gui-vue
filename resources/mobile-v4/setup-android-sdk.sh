#!/usr/bin/env bash
#
# Installa Android SDK Command-line Tools (Linux/Vagrant) e i pacchetti
# necessari per buildare l'APK di mobile-v4 (compileSdk 35).
#
# Uso (in Vagrant):
#   ./setup-android-sdk.sh
#   source ~/.bashrc   # o: export ANDROID_HOME=...
#   ./compile-android.sh
#
set -euo pipefail

SDK_ROOT="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
CMDLINE_VERSION="11076708"
CMDLINE_ZIP="commandlinetools-linux-${CMDLINE_VERSION}_latest.zip"
CMDLINE_URL="https://dl.google.com/android/repository/${CMDLINE_ZIP}"
# Allineati a android/variables.gradle
PLATFORM="android-35"
BUILD_TOOLS="35.0.0"

echo "============================================================"
echo "  Installazione Android SDK in: ${SDK_ROOT}"
echo "============================================================"

command -v java >/dev/null || {
  echo "Serve JDK 21+ (Capacitor 7). Su Ubuntu/Debian:" >&2
  echo "  sudo apt-get update && sudo apt-get install -y openjdk-21-jdk unzip wget" >&2
  exit 1
}

JAVA_MAJOR="$(java -version 2>&1 | sed -n 's/.*version "\([0-9][0-9]*\).*/\1/p' | head -1)"
if [[ -z "${JAVA_MAJOR}" || "${JAVA_MAJOR}" -lt 21 ]]; then
  echo "Java ${JAVA_MAJOR:-?} trovato: Capacitor 7 richiede JDK 21+." >&2
  echo "  sudo apt-get install -y openjdk-21-jdk" >&2
  echo "  export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64" >&2
  exit 1
fi

command -v unzip >/dev/null || { echo "Serve unzip (sudo apt-get install -y unzip)" >&2; exit 1; }
command -v wget >/dev/null || command -v curl >/dev/null || {
  echo "Serve wget o curl" >&2
  exit 1
}

mkdir -p "${SDK_ROOT}/cmdline-tools"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

ZIP_PATH="${TMP_DIR}/${CMDLINE_ZIP}"
echo "------------ download cmdline-tools ---------------"
if command -v wget >/dev/null; then
  wget -q --show-progress -O "${ZIP_PATH}" "${CMDLINE_URL}"
else
  curl -L --progress-bar -o "${ZIP_PATH}" "${CMDLINE_URL}"
fi

echo "------------ estrazione ---------------"
unzip -q -o "${ZIP_PATH}" -d "${TMP_DIR}"
rm -rf "${SDK_ROOT}/cmdline-tools/latest"
mkdir -p "${SDK_ROOT}/cmdline-tools/latest"
# lo zip crea una cartella "cmdline-tools/" da spostare in latest/
mv "${TMP_DIR}/cmdline-tools"/* "${SDK_ROOT}/cmdline-tools/latest/"

SDKMANAGER="${SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager"
yes | "${SDKMANAGER}" --sdk_root="${SDK_ROOT}" --licenses >/dev/null || true

echo "------------ install pacchetti (platform-tools, ${PLATFORM}, build-tools;${BUILD_TOOLS}) ---------------"
yes | "${SDKMANAGER}" --sdk_root="${SDK_ROOT}" \
  "platform-tools" \
  "platforms;${PLATFORM}" \
  "build-tools;${BUILD_TOOLS}"

# Persistenza env per bash
MARKER="# mobile-v4 android sdk"
BASHRC="${HOME}/.bashrc"
if [[ -f "${BASHRC}" ]] && grep -qF "${MARKER}" "${BASHRC}"; then
  echo "ANDROID_HOME già presente in ${BASHRC}"
else
  cat >> "${BASHRC}" <<EOF

${MARKER}
export ANDROID_HOME="${SDK_ROOT}"
export ANDROID_SDK_ROOT="\${ANDROID_HOME}"
export PATH="\${ANDROID_HOME}/cmdline-tools/latest/bin:\${ANDROID_HOME}/platform-tools:\${PATH}"
EOF
  echo "Aggiunto ANDROID_HOME a ${BASHRC}"
fi

export ANDROID_HOME="${SDK_ROOT}"
export ANDROID_SDK_ROOT="${SDK_ROOT}"

echo ""
echo "============================================================"
echo "  SDK pronto: ${SDK_ROOT}"
echo ""
echo "  Nella shell corrente:"
echo "    export ANDROID_HOME=\"${SDK_ROOT}\""
echo "    export ANDROID_SDK_ROOT=\"\${ANDROID_HOME}\""
echo ""
echo "  Poi:"
echo "    ./compile-android.sh"
echo "============================================================"
