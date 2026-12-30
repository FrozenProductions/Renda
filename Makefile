APP := Renda.app/Contents
SIGN_IDENTITY ?= -

.PHONY: build run
build:
	swift build $(SWIFT_FLAGS) -c release
	mkdir -p $(APP)/MacOS $(APP)/Resources
	install -m 755 "$$(swift build $(SWIFT_FLAGS) -c release --show-bin-path)/Renda" $(APP)/MacOS/Renda
	strip -x $(APP)/MacOS/Renda
	cp Resources/Info.plist $(APP)/
	xcrun actool Resources/AppIcon.icon --app-icon AppIcon --platform macosx --target-device mac --minimum-deployment-target 26.0 --compile $(APP)/Resources --output-partial-info-plist .build/icon.plist
	/usr/libexec/PlistBuddy -c "Merge .build/icon.plist" $(APP)/Info.plist
	codesign --force --sign "$(SIGN_IDENTITY)" Renda.app
	codesign --verify --strict Renda.app

run:
	@test -x $(APP)/MacOS/Renda || $(MAKE) build
	open Renda.app
