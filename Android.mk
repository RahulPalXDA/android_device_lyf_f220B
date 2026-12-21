LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),f220b)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
