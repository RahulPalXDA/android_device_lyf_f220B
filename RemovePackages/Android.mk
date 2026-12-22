LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_PACKAGE_NAME := RemovePackages
LOCAL_MODULE_TAGS := optional
LOCAL_CERTIFICATE := platform
LOCAL_DEX_PREOPT := false
LOCAL_OVERRIDES_PACKAGES := \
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
include $(BUILD_PACKAGE)
