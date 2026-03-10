# THANKS for INITIAL GUIDANCE:
# https://code.tutsplus.com/tutorials/advanced-android-getting-started-with-the-ndk--mobile-2152
# original location:
# http://mobile.tutsplus.com/tutorials/android/ndk-tutorial/

LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)  

LOCAL_LDLIBS := -llog

LOCAL_MODULE    := sqlc-evplus-ndk-driver

# TODO DEFINE THESE IN ONE PLACE
OPENSSL_VERSION = 3.5.5
SQLCIPHER_VERSION = 4.13.0

LOCAL_C_INCLUDES += $(LOCAL_PATH)/../openssl-crypto-build/$(TARGET_ARCH_ABI)/openssl-$(OPENSSL_VERSION)/include
LOCAL_C_INCLUDES += $(LOCAL_PATH)/../sqlcipher-source-build/sqlcipher-$(SQLCIPHER_VERSION)

LOCAL_C_INCLUDES += $(LOCAL_PATH)/../sqlite3-regexp-cached
LOCAL_C_INCLUDES += $(LOCAL_PATH)/../libb64-core
LOCAL_C_INCLUDES += $(LOCAL_PATH)/../sqlite3-base64

LOCAL_CFLAGS += -DSQLITE_THREADSAFE=1
LOCAL_CFLAGS += -DSQLITE_DEFAULT_SYNCHRONOUS=3
LOCAL_CFLAGS += -DSQLITE_DEFAULT_MEMSTATUS=0
LOCAL_CFLAGS += -DSQLITE_OMIT_DECLTYPE
LOCAL_CFLAGS += -DSQLITE_OMIT_DEPRECATED
LOCAL_CFLAGS += -DSQLITE_OMIT_PROGRESS_CALLBACK
LOCAL_CFLAGS += -DSQLITE_OMIT_SHARED_CACHE
LOCAL_CFLAGS += -DSQLITE_TEMP_STORE=3 # ref: https://github.com/sqlcipher/sqlcipher/issues/108#issuecomment-359255500
LOCAL_CFLAGS += -DSQLITE_OMIT_LOAD_EXTENSION
LOCAL_CFLAGS += -DSQLITE_ENABLE_FTS3 -DSQLITE_ENABLE_FTS3_PARENTHESIS
LOCAL_CFLAGS += -DSQLITE_ENABLE_FTS4
LOCAL_CFLAGS += -DSQLITE_ENABLE_FTS5
LOCAL_CFLAGS += -DSQLITE_ENABLE_RTREE
LOCAL_CFLAGS += -DSQLITE_ENABLE_JSON1
LOCAL_CFLAGS += -DSQLITE_HAS_CODEC
LOCAL_CFLAGS += -DSQLITE_EXTRA_INIT=sqlcipher_extra_init
LOCAL_CFLAGS += -DSQLITE_EXTRA_SHUTDOWN=sqlcipher_extra_shutdown

# new stable default page size ref:
# - http://sqlite.org/releaselog/3_12_0.html
# - http://sqlite.org/pgszchng2016.html
LOCAL_CFLAGS += -DSQLITE_DEFAULT_PAGE_SIZE=4096
LOCAL_CFLAGS += -DSQLITE_DEFAULT_CACHE_SIZE=-2000

LOCAL_SRC_FILES := ../native/sqlc_all.c

LOCAL_LDLIBS += $(LOCAL_PATH)/../openssl-crypto-build/$(TARGET_ARCH_ABI)/openssl-$(OPENSSL_VERSION)/libcrypto.a

include $(BUILD_SHARED_LIBRARY)
