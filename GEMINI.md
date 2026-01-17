# GEMINI.md - PortKiller Context

This file provides instructional context for Gemini when working on the PortKiller project.

## Project Overview
PortKiller is a native macOS status bar utility designed to help developers identify and terminate processes occupying network ports. It is built using Swift and SwiftUI, specifically utilizing `MenuBarExtra` for its primary interface.

### Main Technologies
- **Language:** Swift
- **UI Framework:** SwiftUI
- **Core Logic:** System command execution (`lsof`, `kill`) via `Foundation.Process`.
- **Data Persistence:** `UserDefaults` via `SettingsManager`.
- **Concurrency:** `Combine` for reactive updates and `DispatchQueue` for background processing.

### Architecture
The project follows a standard MVVM (Model-View-ViewModel) pattern:
- **Models:** `PortInfo` and `ProcessInfo` (defined in `Models.swift`). `ProcessInfo` now includes `cwd` (Current Working Directory).
- **ViewModels:** `PortViewModel` handles state, filtering, and interaction logic.
- **Services:**
    - `ProcessService`: Executes `lsof` and `kill` commands. It performs a two-step `lsof` lookup: first for ports, then a batched lookup for CWDs.
    - `SettingsManager`: Manages application preferences and persistence.
    - `NotificationManager`: Handles user-facing success/error notifications.
- **Views:**
    - `MainMenuView`: Primary status bar dropdown.
    - `SettingsView`: Preferences window.
    - `AboutView`: Application information and credits.

## Building and Running
The project uses a custom `Makefile` for build automation instead of traditional `.xcodeproj` or `Package.swift` management.

- **Build:** `make` (Creates `PortKiller.app` in the root).
- **Run:** `make run` (Builds and opens the application).
- **Test:** `make test` (Compiles and runs unit tests using `ProcessServiceTests.swift`).
- **Clean:** `make clean` (Removes build artifacts).

## Development Conventions
- **System Commands:** The app relies on `/usr/sbin/lsof` for process discovery and `/bin/kill` for termination.
- **Non-Sandboxed:** The app requires `com.apple.security.app-sandbox` set to `false` (or removed) in its entitlements to interact with other processes.
- **Filtering:** The app filters `lsof` output to show only processes owned by the current user (`NSUserName()`).
- **Whitelisting:** Users can exclude specific ports or process names from the list via the Settings window.
- **Code Style:** Prefers standard SwiftUI patterns and idiomatic Swift. Service logic should remain separate from ViewModels.
- **Window Management:** Secondary windows (Settings, About) are managed via `WindowGroup` in `PortKillerApp` and opened using SwiftUI's `openWindow` environment action.

## Key Files
- `PortKiller/Services/ProcessService.swift`: Core logic for parsing `lsof` and killing processes. Contains logic for fetching CWD.
- `PortKiller/ViewModels/PortViewModel.swift`: Orchestrates data flow, filtering logic, and timer-based refreshes.
- `PortKiller/Views/MainMenuView.swift`: The primary UI displayed when clicking the menu bar icon.
- `PortKiller/Views/AboutView.swift`: Displays app version and developer info.
- `Makefile`: Defines the custom build process and test runner.
- `spec.md`: Contains the original product specification.
- `todo.md`: Tracks development progress and roadmap phases.