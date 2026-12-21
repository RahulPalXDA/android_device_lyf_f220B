#!/bin/bash
# Generate vendor/lyf/f220b makefiles from device/lyf/f220b/proprietary-files.txt.

set -e

VENDOR=lyf
DEVICE=f220b

MY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CM_ROOT="$(cd "${MY_DIR}/../../.." && pwd)"
OUTDIR="${CM_ROOT}/vendor/${VENDOR}/${DEVICE}"
PROP_FILE="${MY_DIR}/proprietary-files.txt"

# Vendor shared libraries linked directly via LOCAL_SHARED_LIBRARIES by CM-13.0 modules
PREBUILT_LIBS=(
    "libtime_genoff:vendor/lib/libtime_genoff.so"
    "libbtnv:vendor/lib/libbtnv.so"
    "libqmiservices:vendor/lib/libqmiservices.so"
    "libqmi_cci:vendor/lib/libqmi_cci.so"
    "libidl:vendor/lib/libidl.so"
)

is_prebuilt_rel() {
    local target="$1"
    for entry in "${PREBUILT_LIBS[@]}"; do
        [ "${entry#*:}" = "${target}" ] && return 0
    done
    return 1
}

mkdir -p "${OUTDIR}"

cat << 'EOF' > "${OUTDIR}/BoardConfigVendor.mk"
# Automatically generated file. DO NOT MODIFY
# Proprietary overrides for LYF F220B
EOF

{
    echo 'LOCAL_PATH := $(call my-dir)'
    echo ""
    echo "ifeq (\$(TARGET_DEVICE),${DEVICE})"
    echo ""
    for entry in "${PREBUILT_LIBS[@]}"; do
        MOD="${entry%%:*}"
        REL="${entry#*:}"
        cat << EOF
include \$(CLEAR_VARS)
LOCAL_MODULE := ${MOD}
LOCAL_MODULE_OWNER := ${VENDOR}
LOCAL_SRC_FILES := proprietary/${REL}
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := .so
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
LOCAL_MODULE_PATH := \$(TARGET_OUT_VENDOR_SHARED_LIBRARIES)
include \$(BUILD_PREBUILT)

EOF
    done
    echo "endif"
} > "${OUTDIR}/Android.mk"

{
    echo "# Automatically generated file. DO NOT MODIFY"
    echo "# Proprietary vendor makefile for LYF F220B"
    echo ""
    echo "\$(call inherit-product, vendor/${VENDOR}/${DEVICE}/${DEVICE}-vendor-blobs.mk)"
    echo ""
    echo "PRODUCT_PACKAGES += \\"
    TOTAL_PB=${#PREBUILT_LIBS[@]}
    for i in "${!PREBUILT_LIBS[@]}"; do
        MOD="${PREBUILT_LIBS[$i]%%:*}"
        if [ "$i" -lt $((TOTAL_PB - 1)) ]; then
            echo "    ${MOD} \\"
        else
            echo "    ${MOD}"
        fi
    done
} > "${OUTDIR}/${DEVICE}-vendor.mk"

BLOBS=()
while IFS= read -r LINE || [ -n "${LINE}" ]; do
    LINE="${LINE%%#*}"
    LINE="${LINE#"${LINE%%[![:space:]]*}"}"
    LINE="${LINE%"${LINE##*[![:space:]]}"}"
    [ -z "${LINE}" ] && continue
    is_prebuilt_rel "${LINE}" && continue
    BLOBS+=("${LINE}")
done < "${PROP_FILE}"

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

echo "Generated vendor makefiles (${#SORTED[@]} copied blobs + ${#PREBUILT_LIBS[@]} prebuilt libs) in ${OUTDIR}"
