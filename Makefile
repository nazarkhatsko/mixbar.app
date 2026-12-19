.PHONY: build debug test run install uninstall dist package clean

build:          ## Build build/MixBar.app (release)
	./scripts/build.sh

debug:          ## Debug build
	CONFIG=debug ./scripts/build.sh

test:           ## Run the unit tests
	swift test

run: build      ## Build and run from the build/ folder
	-pkill -x MixBar; sleep 0.3
	open build/MixBar.app

install:        ## Build, install into ~/Applications and launch
	./scripts/install.sh

uninstall:      ## Remove the app (per-app volumes are kept)
	./scripts/uninstall.sh

dist: package   ## Alias for `make package`

package:        ## Build release packages (ZIP + DMG) into build/dist/
	./scripts/package.sh

clean:
	rm -rf .build build
