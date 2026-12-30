include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = AciesPrefs

# Inherited from the root Makefile via `export PACKAGE_VERSION`.
PACKAGE_VERSION ?= 0.0.0

AciesPrefs_FRAMEWORKS = SwiftUI
AciesPrefs_FILES = $(shell find Sources/AciesPrefs -name '*.swift') $(shell find Sources/AciesPrefsC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
AciesPrefs_SWIFTFLAGS = -ISources/AciesPrefsC/include
AciesPrefs_INSTALL_PATH = /Library/PreferenceBundles
AciesPrefs_CFLAGS = -fobjc-arc -ISources/AciesPrefsC/include

include $(THEOS_MAKE_PATH)/bundle.mk

# Inject the package version into the staged bundle's Info.plist.
after-AciesPrefs-stage::
	@plutil -replace CFBundleShortVersionString -string "$(PACKAGE_VERSION)" \
		"$(THEOS_STAGING_DIR)/Library/PreferenceBundles/AciesPrefs.bundle/Info.plist"
	@plutil -replace CFBundleVersion -string "$(PACKAGE_VERSION)" \
		"$(THEOS_STAGING_DIR)/Library/PreferenceBundles/AciesPrefs.bundle/Info.plist"
