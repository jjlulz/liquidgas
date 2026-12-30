TARGET := iphone:clang:latest:12.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidAssSettings

LiquidAssSettings_FILES = $(abspath Tweak.x) \
                		  ../LiquidAssPrefs/LGPrefsLiquidSlider.m \
                       	  ../LiquidAssPrefs/LGPrefsLiquidSwitch.m \
                          ../Shared/LGFramework.m \
                          ../Shared/LGLiveBackdropView.m \
                          $(abspath ../Shared/LGGlassKit.x) \
                          ../Shared/LGSharedSupport.m \
                          ../Shared/LGIOS12Compat.m
LiquidAssSettings_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unguarded-availability-new -include $(THEOS_PROJECT_DIR)/../Shared/LGIOS12Compat.h
LiquidAssSettings_USE_MODULES = 0
LiquidAssSettings_FRAMEWORKS = UIKit QuartzCore CoreText CoreGraphics CoreMotion

ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
LiquidAssSettings_LIBRARIES += roothide
endif

include $(THEOS_MAKE_PATH)/tweak.mk
