#!/bin/bash
# Generate vendor/lyf/f220b makefiles from device/lyf/f220b/proprietary-files.txt.

set -e

VENDOR=lyf
DEVICE=f220b

MY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CM_ROOT="$(cd "${MY_DIR}/../../.." && pwd)"
OUTDIR="${CM_ROOT}/vendor/${VENDOR}/${DEVICE}"
PROP_FILE="${MY_DIR}/proprietary-files.txt"

mkdir -p "${OUTDIR}"

cat << 'EOF' > "${OUTDIR}/BoardConfigVendor.mk"
# Automatically generated file. DO NOT MODIFY
# Proprietary overrides for LYF F220B
EOF

cat << EOF > "${OUTDIR}/Android.mk"
LOCAL_PATH := \$(call my-dir)

ifeq (\$(TARGET_DEVICE),${DEVICE})
endif
EOF

cat << EOF > "${OUTDIR}/${DEVICE}-vendor.mk"
# Automatically generated file. DO NOT MODIFY
# Proprietary vendor makefile for LYF F220B

\$(call inherit-product, vendor/${VENDOR}/${DEVICE}/${DEVICE}-vendor-blobs.mk)
EOF

BLOBS=()
while IFS= read -r LINE || [ -n "${LINE}" ]; do
    LINE="${LINE%%#*}"
    LINE="${LINE#"${LINE%%[![:space:]]*}"}"
    LINE="${LINE%"${LINE##*[![:space:]]}"}"
    [ -z "${LINE}" ] && continue
    BLOBS+=("${LINE}")
done < "${PROP_FILE}"

# Sort uniquely
mapfile -t SORTED < <(printf '%s\n' "${BLOBS[@]}" | sort -u)

{
    echo "# Automatically generated file. DO NOT MODIFY"
    echo "# Proprietary blobs for LYF F220B (MSM8909 / Android 6.0.1)"
    echo ""
    echo "PRODUCT_COPY_FILES += \\"
    TOTAL=${#SORTED[@]}
    for i in "${!SORTED[@]}"; do
        REL="${SORTED[$i]}"
        if [ "$i" -lt $((TOTAL - 1)) ]; then
            echo "    vendor/${VENDOR}/${DEVICE}/proprietary/${REL}:system/${REL} \\"
        else
            echo "    vendor/${VENDOR}/${DEVICE}/proprietary/${REL}:system/${REL}"
        fi
    done
} > "${OUTDIR}/${DEVICE}-vendor-blobs.mk"

echo "Generated vendor makefiles for ${#SORTED[@]} blobs in ${OUTDIR}"
