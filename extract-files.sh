#!/bin/bash
# Extract proprietary blobs for LYF F220B from a stock system.raw.img using debugfs.
# Usage: ./extract-files.sh [path/to/system.raw.img]

set -e

VENDOR=lyf
DEVICE=f220b
SRC_IMG="${1:-/home/rahul/Music/Project/f220b_edl_flash/images/system.raw.img}"

MY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CM_ROOT="$(cd "${MY_DIR}/../../.." && pwd)"
VENDOR_BASE="${CM_ROOT}/vendor/${VENDOR}/${DEVICE}/proprietary"
PROP_FILE="${MY_DIR}/proprietary-files.txt"

if [ ! -f "${SRC_IMG}" ]; then
    echo "Error: system image not found at ${SRC_IMG}" >&2
    exit 1
fi

command -v debugfs >/dev/null 2>&1 || {
    echo "Error: debugfs (e2fsprogs) is required" >&2
    exit 1
}

rm -rf "${VENDOR_BASE}"
mkdir -p "${VENDOR_BASE}"

COUNT=0
while IFS= read -r LINE || [ -n "${LINE}" ]; do
    LINE="${LINE%%#*}"
    LINE="${LINE#"${LINE%%[![:space:]]*}"}"
    LINE="${LINE%"${LINE##*[![:space:]]}"}"
    [ -z "${LINE}" ] && continue

    OUT="${VENDOR_BASE}/${LINE}"
    mkdir -p "$(dirname "${OUT}")"
    debugfs -R "dump /${LINE} ${OUT}" "${SRC_IMG}" >/dev/null 2>&1
    if [ ! -s "${OUT}" ]; then
        echo "Warning: failed or empty: ${LINE}" >&2
        rm -f "${OUT}"
        continue
    fi
    case "${LINE}" in
        bin/*|vendor/bin/*) chmod 0755 "${OUT}" ;;
        *) chmod 0644 "${OUT}" ;;
    esac
    COUNT=$((COUNT + 1))
done < "${PROP_FILE}"

echo "Extracted ${COUNT} blobs to ${VENDOR_BASE}"
"${MY_DIR}/setup-makefiles.sh"
