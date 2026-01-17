# PortKiller: MacOS Status Bar Utility

## Overview
PortKiller is a native macOS application designed for developers to quickly identify and terminate processes occupying network ports. It resides in the macOS status bar for immediate access and provides a clean, grouped view of active connections.

## Technical Architecture
- **Platform:** macOS 14+ (Native)
- **Framework:** Swift, SwiftUI (`MenuBarExtra`)
- **Distribution:** Direct distribution (non-sandboxed) via website (Developer ID signed).
- **Data Source:** Parsing system output from `lsof -i -P -n`.
- **Termination Logic:** Issues `SIGKILL` to the specific PID holding the port.
- **Permissions:** Operates within standard user permissions (no privileged helper tool).

## Core Features

### 1. Status Bar Interface
- **Grouped List:** Ports are grouped by Process Name.
- **Tabs (Segmented Control):**
    - **Active:** Processes currently holding open ports.
    - **Inactive:** "Ghost" ports in `TIME_WAIT` or `CLOSE_WAIT` states.
- **Search:** A search bar at the top of the dropdown to filter by port number.
- **Inline Confirmation:** Clicking the "Kill" icon changes the button to "Confirm?" to prevent accidental termination without leaving the menu.
- **Refresh:** Manual refresh button; optional auto-refresh based on settings.

### 2. Whitelist / Exclude List
- Users can hide specific ports or processes from the list.
- Configurable by:
    - **Port Number** (e.g., 5432, 27017).
    - **Process Name** (e.g., `postgres`, `docker`).

### 3. Success & Feedback
- **Visual Feedback:** The status bar icon briefly animates (e.g., flashes or shows a checkmark) upon successful termination.
- **Notifications:** User-configurable system notifications for success or error messages.
- **List Update:** The terminated process/port is immediately removed from the view.

### 4. Settings Window (Separate Window)
- **Auto-Refresh:** Toggle and interval slider (e.g., 1 min, 5 mins, 15 mins).
- **Notifications:** Enable/Disable success/error notifications.
- **Whitelist Management:** Add/Remove entries for excluded ports and processes.
- **Launch at Login:** Option to start the app automatically when the user logs in.

## UI/UX Principles
- **Clarity:** Use system-standard icons and typography.
- **Efficiency:** Minimize clicks to reach the "Kill" action.
- **Native Feel:** Adhere to macOS Human Interface Guidelines for Menu Bar utilities.