import Foundation
import Combine
import ServiceManagement

class SettingsManager: ObservableObject {
    static let shared = SettingsManager()
    
    @Published var launchAtLoginEnabled: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLoginEnabled, forKey: "launchAtLoginEnabled")
            updateLaunchAtLogin()
        }
    }
    
    @Published var autoRefreshEnabled: Bool {
        didSet { UserDefaults.standard.set(autoRefreshEnabled, forKey: "autoRefreshEnabled") }
    }
    
    @Published var autoRefreshInterval: Double {
        didSet { UserDefaults.standard.set(autoRefreshInterval, forKey: "autoRefreshInterval") }
    }
    
    @Published var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled") }
    }
    
    @Published var whitelistPorts: [Int] {
        didSet { UserDefaults.standard.set(whitelistPorts, forKey: "whitelistPorts") }
    }
    
    @Published var whitelistProcesses: [String] {
        didSet { UserDefaults.standard.set(whitelistProcesses, forKey: "whitelistProcesses") }
    }
    
    init() {
        self.launchAtLoginEnabled = UserDefaults.standard.bool(forKey: "launchAtLoginEnabled")
        self.autoRefreshEnabled = UserDefaults.standard.bool(forKey: "autoRefreshEnabled")
        let interval = UserDefaults.standard.double(forKey: "autoRefreshInterval")
        self.autoRefreshInterval = interval == 0 ? 60 : interval
        
        self.notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        self.whitelistPorts = UserDefaults.standard.array(forKey: "whitelistPorts") as? [Int] ?? []
        self.whitelistProcesses = UserDefaults.standard.stringArray(forKey: "whitelistProcesses") ?? []
    }
    
    private func updateLaunchAtLogin() {
        let service = SMAppService.mainApp
        if launchAtLoginEnabled {
            try? service.register()
        } else {
            try? service.unregister()
        }
    }
    
    func addPortToWhitelist(_ port: Int) {
        if !whitelistPorts.contains(port) {
            whitelistPorts.append(port)
        }
    }
    
    func removePortFromWhitelist(_ port: Int) {
        whitelistPorts.removeAll { $0 == port }
    }
    
    func addProcessToWhitelist(_ name: String) {
        if !whitelistProcesses.contains(name) {
            whitelistProcesses.append(name)
        }
    }
    
    func removeProcessFromWhitelist(_ name: String) {
        whitelistProcesses.removeAll { $0 == name }
    }
}