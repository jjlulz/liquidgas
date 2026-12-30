TARGET := iphone:clang:latest:12.0
ARCHS := arm64
THEOS_OBJ_DIR_NAME := obj/ios12
THEOS_STAGING_DIR_NAME := _/ios12
THEOS_PACKAGE_DIR_NAME := packages/ios12
USE_DEPS := 1

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = liquidass

liquidass_FILES = $(abspath Tweak.x) \
                  $(wildcard Hooks/*.x) $(wildcard Hooks/Clock/*.x) $(wildcard Hooks/Clock/*.m) \
                  $(wildcard LiquidAssPrefs/LGPrefsLiquid*.m) $(abspath LiquidAssPrefs/LGDiagnosticsExport.m) \
                  $(wildcard Shared/*.[xm]) $(abspath Shared/LGClockEditorField.mm)
liquidass_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unguarded-availability-new -include $(THEOS_PROJECT_DIR)/Shared/LGIOS12Compat.h \
                   -DLG_PACKAGE_VERSION='@"$(shell sed -n 's/^Version: //p' control | head -n 1)"'
liquidass_CCFLAGS = -std=c++17 -Wno-error=#warnings
liquidass_USE_MODULES = 0
liquidass_FRAMEWORKS = UIKit QuartzCore CoreText CoreGraphics CoreMotion Metal MetalKit

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/tweak.mk

# iOS 12 port: stage shader source beside the tweak. No backboardd binary/plist.
after-stage::
	@mkdir -p $(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries
	@cp Shared/LiquidGlassFragment.metal $(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/LiquidAssLiquidGlass.metal
	@cp Shared/LiquidGlassVertex.metal $(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/LiquidAssLiquidGlassVertex.metal
	@mkdir -p $(THEOS_STAGING_DIR)/usr/include/LiquidAss
	@cp Shared/LGLiquidGlass.h $(THEOS_STAGING_DIR)/usr/include/LiquidAss/
