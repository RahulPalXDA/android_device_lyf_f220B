#
# Copyright (C) 2018 The TwrpBuilder Open-Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

PRODUCT_COPY_FILES += \
    device/Nokia/Argon/rootdir/init.rc:root/init.rc \
    device/Nokia/Argon/rootdir/ueventd.rc:root/ueventd.rc \
    device/Nokia/Argon/rootdir/file_contexts:root/file_contexts \
    device/Nokia/Argon/rootdir/property_contexts:root/property_contexts \
    device/Nokia/Argon/rootdir/seapp_contexts:root/seapp_contexts \
    device/Nokia/Argon/rootdir/sepolicy:root/sepolicy \
    device/Nokia/Argon/rootdir/etc/recovery.fstab:root/etc/recovery.fstab

PRODUCT_DEVICE := f220b
PRODUCT_NAME := cm_f220b
PRODUCT_BRAND := qcom
PRODUCT_MODEL := F220B
PRODUCT_MANUFACTURER := qcom
