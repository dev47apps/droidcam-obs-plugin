# Copyright (C) 2022 DEV47APPS, github.com/dev47apps
#
#
# The build can be configured with env variables while invoking `make`.
# Variables with ?= are configurable:
#
# Example: `LIBUSBMUXD=libusbmuxd-2.0  make`
# Example: `ALLOW_STATIC=yes  make`
#
#

ALLOW_STATIC ?= no    # Allow static linking some deps
ENABLE_GUI   ?= no    # Enable Gui components (links with Qt)


# libimobiledevice for static linking
IMOBILEDEV_DIR ?= /opt/libimobiledevice
IMOBILEDEV_LIB ?= $(IMOBILEDEV_DIR)/lib


# libjpeg-turbo for static linking
JPEG_DIR ?= /opt/libjpeg-turbo
JPEG_LIB ?= $(JPEG_DIR)/lib$(shell getconf LONG_BIT)


# other overrides
QT_INCLUDES     ?=
LIBOBS_INCLUDES ?= /usr/include/obs
FFMPEG_INCLUDES ?= /usr/include/ffmpeg


# library names for dynamic linking
LIBTURBOJPEG   ?= libturbojpeg
LIBUSBMUXD     ?= libusbmuxd-2.0
LIBIMOBILEDEV  ?= libimobiledevice-1.0

#
define ADD_Lib =
	INCLUDES += $(shell pkg-config --cflags-only-I  $(1))
	LDD_LIBS += $(shell pkg-config --libs-only-l  $(1))
	PKG_DEPS += $(1)
endef

ifeq "$(ALLOW_STATIC)" "yes"
CXXFLAGS += -DALLOW_STATIC=1
INCLUDES += -I$(IMOBILEDEV_DIR)/include
INCLUDES += -I$(JPEG_DIR)/include

STATIC += $(JPEG_LIB)/libturbojpeg.a
STATIC += $(IMOBILEDEV_LIB)/libimobiledevice.a
STATIC += $(IMOBILEDEV_LIB)/libusbmuxd.a
STATIC += $(IMOBILEDEV_LIB)/libplist-2.0.a

else
$(eval	$(call ADD_Lib,$(LIBTURBOJPEG)))
$(eval	$(call ADD_Lib,$(LIBUSBMUXD)))
$(eval	$(call ADD_Lib,$(LIBIMOBILEDEV)))
endif

ifdef DROIDCAM_OVERRIDE
CXXFLAGS += -DDROIDCAM_OVERRIDE=1
ENABLE_GUI=yes
endif

ifeq "$(ENABLE_GUI)" "yes"
CXXFLAGS += -DENABLE_GUI=1
include linux/gui.mk
endif

INCLUDES += -I$(LIBOBS_INCLUDES)
INCLUDES += -I$(FFMPEG_INCLUDES)

LDD_LIBS += -lobs
LDD_FLAG += -shared

# Fail the build if any pkg-config dependency is missing
.PHONY: check_deps
check_deps:
	$(if $(PKG_DEPS),pkg-config --print-errors --exists $(PKG_DEPS))

$(LIB_DLL): | check_deps
