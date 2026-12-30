MODULES = shook

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Acies

Acies_FRAMEWORKS = AVKit MediaPlayer
Acies_PRIVATE_FRAMEWORKS = CoverSheet MediaRemote SpringBoard SpringBoardServices
Acies_FILES = $(shell find Sources/Acies -name '*.swift')
Acies_FILES += $(shell find Sources/AciesC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
Acies_FILES += $(shell find Sources/AciesLoader -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
Acies_SWIFTFLAGS = -ISources/AciesC/include
Acies_CFLAGS = -fobjc-arc -ISources/AciesC/include -ISources/AciesLoader/include

include $(THEOS_MAKE_PATH)/tweak.mk
