#!/usr/bin/env bash
# ==============================================================================
# WarpNest Open-Source Runtime Acquisition Script
# Downloads and verifies community open-source Wine builds for macOS.
# Conforms to Principle #7: 100% Open-Source, Zero Proprietary Binaries.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENGINES_DIR="${WORKSPACE_ROOT}/engines"
DEFAULT_TARGET_DIR="${ENGINES_DIR}/wine-default"

DEFAULT_RELEASE_VERSION="11.21"
DEFAULT_URL="https://github.com/Gcenx/macOS_Wine_builds/releases/download/${DEFAULT_RELEASE_VERSION}/wine-staging-${DEFAULT_RELEASE_VERSION}-osx64.tar.xz"

LOCAL_TARBALL=""
EXPECTED_SHA256=""
ALLOW_UNVERIFIED_LOCAL="false"

usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  --local <path>              Extract an already-downloaded Wine tarball (.tar.xz or .tar.gz)"
    echo "  --sha256 <hex>              Expected SHA-256 checksum (REQUIRED for remote downloads)"
    echo "  --allow-unverified-local    Allow local archive without --sha256 (developer testing only)"
    echo "  --version <ver>             Specify Wine version to download (default: ${DEFAULT_RELEASE_VERSION})"
    echo "  --url <url>        Specify direct download URL"
    echo "  --target <dir>     Destination directory (default: ${DEFAULT_TARGET_DIR})"
    echo "  --help             Show this help message"
    exit 0
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --local)
            LOCAL_TARBALL="$2"
            shift 2
            ;;
        --sha256)
            EXPECTED_SHA256="$2"
            shift 2
            ;;
        --allow-unverified-local)
            ALLOW_UNVERIFIED_LOCAL="true"
            shift 1
            ;;
        --version)
            DEFAULT_RELEASE_VERSION="$2"
            DEFAULT_URL="https://github.com/Gcenx/macOS_Wine_builds/releases/download/${DEFAULT_RELEASE_VERSION}/wine-staging-${DEFAULT_RELEASE_VERSION}-osx64.tar.xz"
            shift 2
            ;;
        --url)
            DEFAULT_URL="$2"
            shift 2
            ;;
        --target)
            DEFAULT_TARGET_DIR="$2"
            shift 2
            ;;
        --help)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

mkdir -p "${ENGINES_DIR}"

if [[ -n "${LOCAL_TARBALL}" ]]; then
    if [[ ! -f "${LOCAL_TARBALL}" ]]; then
        echo "Error: Specified local archive does not exist: ${LOCAL_TARBALL}"
        exit 1
    fi
    SOURCE_ARCHIVE="${LOCAL_TARBALL}"
    echo "Using local Wine archive: ${SOURCE_ARCHIVE}"
else
    TEMP_DIR=$(mktemp -d /tmp/warpnest_runtime.XXXXXX)
    SOURCE_ARCHIVE="${TEMP_DIR}/wine-runtime.tar.xz"
    echo "Downloading open-source Wine from: ${DEFAULT_URL}"
    echo "Saving to: ${SOURCE_ARCHIVE}"

    if ! curl -L --fail --progress-bar "${DEFAULT_URL}" -o "${SOURCE_ARCHIVE}"; then
        echo "Download failed. Please check network connectivity or provide an existing archive using --local."
        rm -rf "${TEMP_DIR}"
        exit 1
    fi
fi

if [[ -n "${EXPECTED_SHA256}" ]]; then
    ACTUAL_SHA256=$(shasum -a 256 "${SOURCE_ARCHIVE}" | awk '{print $1}')
    if [[ "${ACTUAL_SHA256}" != "${EXPECTED_SHA256}" ]]; then
        echo "SECURITY ERROR: SHA-256 mismatch! Expected ${EXPECTED_SHA256}, got ${ACTUAL_SHA256}"
        [[ -z "${LOCAL_TARBALL}" ]] && rm -rf "${TEMP_DIR}"
        exit 1
    fi
    echo "SHA-256 verified: ${ACTUAL_SHA256}"
elif [[ -n "${LOCAL_TARBALL}" && "${ALLOW_UNVERIFIED_LOCAL}" == "true" ]]; then
    echo "Developer local override: computing SHA-256 for audit log:"
    shasum -a 256 "${SOURCE_ARCHIVE}"
else
    echo "SECURITY ERROR: --sha256 <hex> is required for runtime verification (P0-002)."
    [[ -z "${LOCAL_TARBALL}" ]] && rm -rf "${TEMP_DIR}"
    exit 1
fi

echo "Validating archive entries against path traversal..."
if tar -tf "${SOURCE_ARCHIVE}" | grep -qE '(^/|\.\.)'; then
    echo "SECURITY ERROR: Archive contains unsafe absolute or '..' traversal paths."
    [[ -z "${LOCAL_TARBALL}" ]] && rm -rf "${TEMP_DIR}"
    exit 1
fi

echo "Extracting runtime to temporary extraction directory..."
EXTRACT_TMP=$(mktemp -d /tmp/warpnest_extract.XXXXXX)
tar --no-same-owner -xf "${SOURCE_ARCHIVE}" -C "${EXTRACT_TMP}"

# Detect extraction layout
FOUND_WINE_DIR=""
if [[ -f "${EXTRACT_TMP}/bin/wine" || -f "${EXTRACT_TMP}/bin/wine64" ]]; then
    FOUND_WINE_DIR="${EXTRACT_TMP}"
elif [[ -f "${EXTRACT_TMP}/wswine.bundle/bin/wine" || -f "${EXTRACT_TMP}/wswine.bundle/bin/wine64" ]]; then
    FOUND_WINE_DIR="${EXTRACT_TMP}/wswine.bundle"
elif compgen -G "${EXTRACT_TMP}/*.app/Contents/Resources/wine/bin/wine*" > /dev/null; then
    APP_PATH=$(ls -d "${EXTRACT_TMP}"/*.app | head -n 1)
    FOUND_WINE_DIR="${APP_PATH}/Contents/Resources/wine"
elif compgen -G "${EXTRACT_TMP}/*wine*/bin/wine*" > /dev/null; then
    FOUND_WINE_DIR=$(ls -d "${EXTRACT_TMP}"/*wine* | head -n 1)
else
    echo "Error: Could not locate 'bin/wine' or 'bin/wine64' inside unpacked archive."
    rm -rf "${EXTRACT_TMP}"
    [[ -z "${LOCAL_TARBALL}" ]] && rm -rf "${TEMP_DIR}"
    exit 1
fi

# Staged deployment & behavioral verification BEFORE touching existing target (P0-003, P0-005)
STAGING_DIR="${DEFAULT_TARGET_DIR}.staging"
BACKUP_DIR="${DEFAULT_TARGET_DIR}.backup"
rm -rf "${STAGING_DIR}"
mkdir -p "$(dirname "${DEFAULT_TARGET_DIR}")"
cp -R "${FOUND_WINE_DIR}" "${STAGING_DIR}"

if [[ -f "${STAGING_DIR}/bin/wine" && ! -f "${STAGING_DIR}/bin/wine64" ]]; then
    ln -s "wine" "${STAGING_DIR}/bin/wine64"
fi

if ! "${STAGING_DIR}/bin/wine" --version || ! "${STAGING_DIR}/bin/wineserver" -h >/dev/null 2>&1; then
    echo "ERROR: Staged Wine/wineserver binary failed behavioral check; keeping existing runtime."
    rm -rf "${STAGING_DIR}" "${EXTRACT_TMP}"
    [[ -z "${LOCAL_TARBALL}" ]] && rm -rf "${TEMP_DIR}"
    exit 1
fi

if [[ -d "${DEFAULT_TARGET_DIR}" ]]; then
    rm -rf "${BACKUP_DIR}"
    mv "${DEFAULT_TARGET_DIR}" "${BACKUP_DIR}"
fi
if mv "${STAGING_DIR}" "${DEFAULT_TARGET_DIR}"; then
    rm -rf "${BACKUP_DIR}"
    echo "Atomically activated verified runtime at: ${DEFAULT_TARGET_DIR}"
else
    echo "ERROR: Activation failed; rolling back previous runtime."
    [[ -d "${BACKUP_DIR}" ]] && mv "${BACKUP_DIR}" "${DEFAULT_TARGET_DIR}"
    exit 1
fi

# Clean up (P0-004: never strip com.apple.quarantine automatically)
rm -rf "${EXTRACT_TMP}"
[[ -z "${LOCAL_TARBALL}" ]] && rm -rf "${TEMP_DIR}"

echo "Validating installed engine..."
if [[ -x "${DEFAULT_TARGET_DIR}/bin/wine64" ]]; then
    echo "WarpNest Engine verified successfully at: ${DEFAULT_TARGET_DIR}"
    "${DEFAULT_TARGET_DIR}/bin/wine64" --version || true
else
    echo "Error: wine64 binary is not executable at ${DEFAULT_TARGET_DIR}/bin/wine64"
    exit 1
fi
