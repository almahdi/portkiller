# PortKiller Development Roadmap

## Phase 1: Project Setup & Foundation
- [x] Create macOS SwiftUI project.
- [x] Configure `MenuBarExtra` for the status bar icon.
- [x] Set up basic app lifecycle and project structure.
- [x] Ensure non-sandboxed configuration in Entitlements.

## Phase 2: Data Layer (`lsof` Integration)
- [x] Create `ProcessModel` and `PortModel` data structures.
- [x] Implement `ProcessService` to execute and parse `lsof -i -P -n`.
- [x] Implement filtering logic for "Current User" only.
- [x] Unit tests for `lsof` parsing logic.

## Phase 3: Status Bar UI (Primary View)
- [x] Implement the Segmented Control for "Active" vs "Inactive" tabs.
- [x] Build the grouped list (Process Name -> Ports).
- [x] Add Search Bar functionality for port numbers.
- [x] Implement the Manual Refresh button.

## Phase 4: Process Termination Logic
- [x] Implement `SIGKILL` execution using `Process()`.
- [x] Build the "Inline Confirmation" UI (Button -> "Confirm?").
- [x] Add basic error handling for failed terminations.

## Phase 5: Settings & Persistence
- [x] Create the Settings window UI.
- [x] Implement `UserDefaults` persistence for:
    - [x] Auto-refresh interval.
    - [x] Notification preferences.
    - [x] Launch at login.
- [x] Build the Whitelist management UI (Add/Remove ports & processes).
- [x] Implement filtering logic to apply Whitelist to the main list.

## Phase 6: Feedback & Polish
- [x] Add status bar icon animation for successful actions.
- [x] Implement User Notifications (success/error).
- [x] Implement Launch at Login (using `SMAppService`).
- [x] Final UI/UX styling to match macOS HIG.

## Phase 7: Verification & Testing
- [x] Test with common developer tools (Docker, Node.js, Python servers).
- [x] Verify handling of "Ghost" ports (TIME_WAIT).
- [x] Ensure app stability during high process counts.
- [x] Final build and signature check.
