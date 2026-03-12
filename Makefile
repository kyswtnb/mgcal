APP_NAME = mgcal
BUNDLE_ID = com.kyswtnb.mgcal
BUILD_DIR = build
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
MACOS_DIR = $(APP_BUNDLE)/Contents/MacOS
RESOURCES_DIR = $(APP_BUNDLE)/Contents/Resources
SOURCES = $(wildcard Sources/*.swift)

all: x86 arm universal app

x86:
	mkdir -p $(BUILD_DIR)
	swiftc Sources/CalendarContentView.swift Sources/CalendarPanel.swift Sources/EventManager.swift Sources/MgcalApp.swift Sources/MgcalDelegate.swift Sources/SettingsView.swift Sources/WeeklyGridView.swift Sources/DailyGridView.swift -target x86_64-apple-macosx13.0 -emit-executable -o $(BUILD_DIR)/$(APP_NAME)_x86_64

arm:
	mkdir -p $(BUILD_DIR)
	swiftc Sources/CalendarContentView.swift Sources/CalendarPanel.swift Sources/EventManager.swift Sources/MgcalApp.swift Sources/MgcalDelegate.swift Sources/SettingsView.swift Sources/WeeklyGridView.swift Sources/DailyGridView.swift -target arm64-apple-macosx13.0 -emit-executable -o $(BUILD_DIR)/$(APP_NAME)_arm64

universal: x86 arm
	lipo -create -output $(BUILD_DIR)/$(APP_NAME) $(BUILD_DIR)/$(APP_NAME)_x86_64 $(BUILD_DIR)/$(APP_NAME)_arm64

app: universal
	mkdir -p $(MACOS_DIR)
	mkdir -p $(RESOURCES_DIR)
	cp $(BUILD_DIR)/$(APP_NAME) $(MACOS_DIR)/
	cp Resources/Info.plist $(APP_BUNDLE)/Contents/
	codesign --force --deep --sign - --entitlements Resources/mgcal.entitlements $(APP_BUNDLE)
	@echo "Build complete: $(APP_BUNDLE)"

clean:
	rm -rf $(BUILD_DIR)
