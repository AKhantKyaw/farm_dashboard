#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="3.47.9"
FLUTTER_SDK_DIR="/tmp/farm-dashboard-flutter-${FLUTTER_VERSION}"
FLUTTER_ARCHIVE="/tmp/farm-dashboard-flutter-${FLUTTER_VERSION}.tar.xz"

if [[ -z "${API_URL:-}" ]]; then
  echo "Vercel environment variable API_URL is required." >&2
  exit 1
fi

if [[ ! -x "${FLUTTER_SDK_DIR}/bin/flutter" ]]; then
  curl --fail --location --silent --show-error \
    "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    --output "${FLUTTER_ARCHIVE}"
  mkdir -p "${FLUTTER_SDK_DIR}"
  tar -xf "${FLUTTER_ARCHIVE}" -C "${FLUTTER_SDK_DIR}" --strip-components=1
  rm -f "${FLUTTER_ARCHIVE}"
fi

export PATH="${FLUTTER_SDK_DIR}/bin:${PATH}"
git config --global --add safe.directory "${FLUTTER_SDK_DIR}"
flutter config --no-analytics
flutter pub get
flutter build web --release --base-href / --dart-define="API_URL=${API_URL}"
