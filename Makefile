# PortKiller Makefile

APP_NAME = PortKiller.app
BINARY_NAME = PortKiller
TARGET = arm64-apple-macosx14.0
SDK = $(shell xcrun --show-sdk-path --sdk macosx)

# Source directories
SRC_DIRS = PortKiller/Models PortKiller/Services PortKiller/ViewModels PortKiller/Views PortKiller/App
SOURCES = $(shell find $(SRC_DIRS) -name "*.swift")

# App Bundle Structure
CONTENTS = $(APP_NAME)/Contents
MACOS = $(CONTENTS)/MacOS
RESOURCES = $(CONTENTS)/Resources
BINARY = $(MACOS)/$(BINARY_NAME)

.PHONY: all run clean test

all: $(APP_NAME)

$(APP_NAME): $(SOURCES)
	@echo "🔨 Building $(APP_NAME)..."
	@mkdir -p $(MACOS)
	@mkdir -p $(RESOURCES)
	@swiftc -o $(BINARY) $(SOURCES) \
		-sdk $(SDK) \
		-target $(TARGET) \
		-O
	@cp PortKiller/Resources/Info.plist $(CONTENTS)/Info.plist
	@echo "✅ Build Complete."

run: all
	@echo "🚀 Launching PortKiller..."
	@open $(APP_NAME)

test:
	@echo "🧪 Running Tests..."
	@swiftc PortKiller/Models/Models.swift PortKiller/Services/ProcessService.swift PortKillerTests/ProcessServiceTests.swift -o test_runner
	@./test_runner
	@rm test_runner

clean:
	@echo "🧹 Cleaning up..."
	@rm -rf $(APP_NAME)
	@rm -f test_runner
	@echo "✨ Cleaned."

