LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),f220b)
F220B_DEVICE_PATH := $(LOCAL_PATH)
include $(call all-makefiles-under,$(F220B_DEVICE_PATH))
include $(F220B_DEVICE_PATH)/prebuilt/tt9/Android.mk
endif
