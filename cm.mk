#
# Copyright (C) 2016 The CyanogenMod Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

LOCAL_PATH := device/lyf/f220b

# Inherit common CM configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, vendor/cm/config/common_mini_phone.mk)

# Inherit F220B device configuration
$(call inherit-product, $(LOCAL_PATH)/device.mk)

# Product identification
PRODUCT_NAME := cm_f220b
PRODUCT_DEVICE := f220b
PRODUCT_BRAND := LYF
PRODUCT_MANUFACTURER := LYF
PRODUCT_MODEL := F220B

PRODUCT_GMS_CLIENTID_BASE := android-lyf

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRODUCT_NAME=F220B \
    BUILD_FINGERPRINT="LYF/F220B/msm8909_512:6.0.1/MMB29M/mars03172240:user/dev-keys" \
    PRIVATE_BUILD_DESC="msm8909_512-user 6.0.1 MMB29M eng.mars.20220317.224011 dev-keys"

# Exclude unneeded packages
PRODUCT_PACKAGES := $(filter-out \
    AudioFX \
    BasicDreams \
    CMWallpapers \
    Email \
    Exchange2 \
    LiveWallpapersPicker \
    LockClock \
    PrintSpooler \
    Screencast \
    ThemeChooser, \
    $(PRODUCT_PACKAGES))
