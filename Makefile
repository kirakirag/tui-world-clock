SCHEME := TUIWorldClock
PROJECT := TUIWorldClock.xcodeproj
DERIVED_DATA := build/DerivedData
APP_PATH := $(DERIVED_DATA)/Build/Products/Release/TUIWorldClock.app

.PHONY: build test install release previews icon clean

build:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -configuration Release -derivedDataPath $(DERIVED_DATA) build

test:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -destination "platform=macOS" -derivedDataPath $(DERIVED_DATA) test

install: build
	-killall TUIWorldClock TUIWorldClockWidget 2>/dev/null || true
	rm -rf /Applications/TUIWorldClock.app
	cp -R "$(APP_PATH)" /Applications/TUIWorldClock.app
	/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R /Applications/TUIWorldClock.app
	pluginkit -a /Applications/TUIWorldClock.app/Contents/PlugIns/TUIWorldClockWidget.appex
	-killall TUIWorldClockWidget 2>/dev/null || true
	@echo "Installed /Applications/TUIWorldClock.app — launch once, then right-click Desktop -> Edit Widgets..."

release:
	./scripts/build-release.sh

previews:
	swiftc -swift-version 6 -parse-as-library \
		Shared/TUITheme.swift \
		Shared/CityTimezone.swift \
		Shared/ClockFormatting.swift \
		Shared/WorldClockViews.swift \
		scripts/render-previews.swift \
		-o build/render-previews
	./build/render-previews

icon:
	swift scripts/generate-icon.swift

clean:
	rm -rf build dist
