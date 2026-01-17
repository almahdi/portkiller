import SwiftUI

@main
struct PortKillerApp: App {
    @State private var iconName = "bolt.horizontal.circle.fill"
    
    var body: some Scene {
        MenuBarExtra("PortKiller", systemImage: iconName) {
            MainMenuView()
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ProcessKilled"))) { _ in
                    animateSuccess()
                }
        }
        .menuBarExtraStyle(.window)
        
        Settings {
            SettingsView()
        }
        
        WindowGroup("About", id: "about") {
            AboutView()
        }
        .windowResizability(.contentSize)
        .defaultPosition(.center)
    }
    
    private func animateSuccess() {
        iconName = "checkmark.circle.fill"
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            iconName = "bolt.horizontal.circle.fill"
        }
    }
}
