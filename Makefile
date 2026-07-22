TARGET := iphone:clang:latest:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard mediaserverd

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MyVCam

MyVCam_FILES = Tweak.xm
MyVCam_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
MyVCam_FRAMEWORKS = UIKit AVFoundation CoreMedia CoreVideo CoreImage VideoToolbox Photos PhotosUI QuartzCore IOSurface CoreGraphics ImageIO Foundation CoreFoundation Security Metal
MyVCam_PRIVATE_FRAMEWORKS =
MyVCam_LIBRARIES = substrate
MyVCam_LDFLAGS = -F$(THEOS_VENDOR_LIBRARY_PATH) -lsqlite3.0
MyVCam_WEAK_FRAMEWORKS = 

SUBPROJECTS = MyVCamPrefs

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/aggregate.mk

after-install::
	install.exec "killall -9 SpringBoard mediaserverd 2>/dev/null || true"
