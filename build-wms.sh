#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if ! command -v gradle >/dev/null 2>&1; then
  echo "ERROR: Gradle 8.13 is required but was not found in PATH." >&2
  echo "Install Gradle 8.13, then try again." >&2
  exit 2
fi

GRADLE_VERSION="$(gradle --version | awk '/^Gradle / { print $2; exit }')"
if [[ "$GRADLE_VERSION" != "8.13" ]]; then
  echo "ERROR: This project is pinned to Gradle 8.13; found ${GRADLE_VERSION:-unknown}." >&2
  exit 2
fi

if [[ -z "${ANDROID_HOME:-}" && -z "${ANDROID_SDK_ROOT:-}" ]]; then
  echo "ERROR: ANDROID_HOME or ANDROID_SDK_ROOT is not set." >&2
  echo "Install Android SDK Platform 36 and Build Tools 36.0.0." >&2
  exit 2
fi

echo "[1/4] Building WMS Core APK..."
gradle --no-daemon :android:wms-core:assembleDebug

CORE_APK="$ROOT/android/wms-core/build/outputs/apk/debug/wms-core-debug.apk"
if [[ ! -s "$CORE_APK" ]]; then
  echo "ERROR: Core build reported success but the APK was not found: $CORE_APK" >&2
  exit 3
fi

echo "[2/4] Embedding the real Core APK into WMS Services assets..."
mkdir -p "$ROOT/android/wms-services/src/main/assets"
cp "$CORE_APK" "$ROOT/android/wms-services/src/main/assets/wms-core.apk"

echo "[3/4] Building WMS Services APK..."
gradle --no-daemon :android:wms-services:assembleDebug

SERVICES_APK="$ROOT/android/wms-services/build/outputs/apk/debug/wms-services-debug.apk"
if [[ ! -s "$SERVICES_APK" ]]; then
  echo "ERROR: Services build reported success but the APK was not found: $SERVICES_APK" >&2
  exit 4
fi

mkdir -p "$ROOT/dist"
cp "$CORE_APK" "$ROOT/dist/WMS-Core-debug.apk"
cp "$SERVICES_APK" "$ROOT/dist/WMS-Services-debug.apk"

if command -v apksigner >/dev/null 2>&1; then
  echo "[4/4] Verifying APK signatures..."
  apksigner verify --verbose "$ROOT/dist/WMS-Core-debug.apk"
  apksigner verify --verbose "$ROOT/dist/WMS-Services-debug.apk"
else
  echo "[4/4] APK files created. apksigner was not found; signature verification by CLI was skipped."
fi

( cd "$ROOT/dist" && sha256sum WMS-Core-debug.apk WMS-Services-debug.apk > SHA256SUMS.txt )
echo
echo "Build complete:"
echo "  dist/WMS-Services-debug.apk  (install this first)"
echo "  dist/WMS-Core-debug.apk      (embedded inside Services; standalone copy for inspection)"
echo
echo "NOTE: Both debug APKs use the same local Android debug signing key."
