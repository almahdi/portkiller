import SwiftUI
import Combine

class PortViewModel: ObservableObject {
    @Published var processes: [ProcessInfo] = []
    @Published var searchText: String = ""
    @Published var selectedTab: Tab = .active
    @Published var isRefreshing: Bool = false
    
    enum Tab: String, CaseIterable {
        case active = "Active"
        case inactive = "Inactive"
    }
    
    private let service = ProcessService.shared
    private var cancellables = Set<AnyCancellable>()
    private var timer: AnyCancellable?
    
    init() {
        refresh()
        setupTimer()
        
        // Listen for settings changes to reset timer
        SettingsManager.shared.$autoRefreshEnabled
            .sink { [weak self] _ in self?.setupTimer() }
            .store(in: &cancellables)
        
        SettingsManager.shared.$autoRefreshInterval
            .sink { [weak self] _ in self?.setupTimer() }
            .store(in: &cancellables)
    }
    
    private func setupTimer() {
        timer?.cancel()
        guard SettingsManager.shared.autoRefreshEnabled else { return }
        
        timer = Timer.publish(every: SettingsManager.shared.autoRefreshInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.refresh()
            }
    }
    
    func refresh() {
        isRefreshing = true
        DispatchQueue.global(qos: .userInitiated).async {
            let fetched = self.service.fetchProcesses()
            DispatchQueue.main.async {
                self.processes = fetched
                self.isRefreshing = false
            }
        }
    }
    
    func killProcess(pid: Int) {
        let success = service.killProcess(pid: pid)
        if success {
            NotificationManager.shared.sendNotification(title: "Process Terminated", body: "Successfully killed PID \(pid)")
            NotificationCenter.default.post(name: NSNotification.Name("ProcessKilled"), object: nil)
            refresh()
        } else {
            NotificationManager.shared.sendNotification(title: "Termination Failed", body: "Could not kill PID \(pid)")
            print("Failed to kill process \(pid)")
        }
    }
    
    var filteredProcesses: [ProcessInfo] {
        let settings = SettingsManager.shared
        
        return processes.compactMap { process in
            // Whitelist process check
            if settings.whitelistProcesses.contains(where: { process.name.localizedCaseInsensitiveContains($0) }) {
                return nil
            }
            
            let filteredPorts = process.ports.filter { port in
                // Whitelist port check
                if settings.whitelistPorts.contains(port.port) {
                    return false
                }
                
                // Filter by tab
                let matchesTab: Bool
                if selectedTab == .active {
                    matchesTab = port.state == "LISTEN" || port.state == "" // UDP has no state usually in lsof
                } else {
                    matchesTab = port.state == "TIME_WAIT" || port.state == "CLOSE_WAIT" || port.state == "FIN_WAIT"
                }
                
                if !matchesTab { return false }
                
                // Filter by search text
                if searchText.isEmpty { return true }
                return String(port.port).contains(searchText) || process.name.localizedCaseInsensitiveContains(searchText)
            }
            
            if filteredPorts.isEmpty { return nil }
            
            var filteredProcess = process
            filteredProcess.ports = filteredPorts
            return filteredProcess
        }
    }
}
