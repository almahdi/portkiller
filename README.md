# PortKiller

PortKiller is a native macOS status bar utility designed to help developers identify and terminate processes occupying network ports. Built with Swift and SwiftUI, it sits quietly in your menu bar, ready to free up ports with a single click.

## Features

- **Menu Bar Interface:** Always accessible via the system menu bar.
- **Real-time Monitoring:** View active ports, PIDs, process names, and Current Working Directories (CWD).
- **One-Click Kill:** Terminate processes instantly directly from the dropdown.
- **Smart Filtering:** Automatically shows only processes owned by the current user.
- **Safeguards:** Whitelist specific ports or process names in Settings to prevent accidental termination of critical services.
- **Notifications:** Receive native macOS notifications upon successful termination or errors.

## Installation & Usage

### Prerequisites
- macOS 13.0 (Ventura) or later.
- Command Line Tools for Xcode (for building).

### Build from Source

PortKiller avoids complex Xcode project files in favor of a simple `Makefile` workflow.

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/almahdi/portkiller.git
    cd portkiller
    ```

2.  **Build the application:**
    ```bash
    make
    ```
    This will create `PortKiller.app` in the root directory.

3.  **Run:**
    ```bash
    make run
    ```

4.  **Test:**
    ```bash
    make test
    ```

## Architecture

- **Language:** Swift 5.9+
- **UI Framework:** SwiftUI (`MenuBarExtra`)
- **Core Logic:** Wraps system commands `/usr/sbin/lsof` and `/bin/kill` via `Foundation.Process`.
- **License:** AGPL-3.0

## License

This project is licensed under the [AGPL-3.0 License](LICENSE).

---
Created by [Ali Almahdi](https://ali.ac).
