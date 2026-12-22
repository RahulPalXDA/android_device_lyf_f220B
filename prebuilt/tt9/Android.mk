LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_MODULE := TraditionalT9
LOCAL_SRC_FILES := TraditionalT9.apk
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_OVERRIDES_PACKAGES := \
    LatinIME \
    AudioFX \
    BasicDreams \
    CMWallpapers \
    Email \
    Exchange2 \
    LiveWallpapersPicker \
    LockClock \
    PrintSpooler \
    Screencast \
    ThemeChooser
# Skip dexpreopt for prebuilt APK
LOCAL_DEX_PREOPT := false
include $(BUILD_PREBUILT)
