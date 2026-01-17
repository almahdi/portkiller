import SwiftUI

struct SettingsView: View {
    @StateObject private var settings = SettingsManager.shared
    @State private var newPort: String = ""
    @State private var newProcess: String = ""
    
    var body: some View {
        TabView {
            generalTab
                .tabItem {
                    Label("General", systemImage: "gear")
                }
            
            whitelistTab
                .tabItem {
                    Label("Whitelist", systemImage: "shield")
                }
        }
        .frame(width: 450, height: 350)
        .padding()
    }
    
    private var generalTab: some View {
        Form {
            Toggle("Launch at Login", isOn: $settings.launchAtLoginEnabled)
            
            Divider()
            
            Toggle("Enable Auto-Refresh", isOn: $settings.autoRefreshEnabled)
            
            if settings.autoRefreshEnabled {
                Slider(value: $settings.autoRefreshInterval, in: 10...3600, step: 10) {
                    Text("Refresh Interval: \(Int(settings.autoRefreshInterval))s")
                }
                Text("Refresh every \(Int(settings.autoRefreshInterval)) seconds")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            Toggle("Enable Notifications", isOn: $settings.notificationsEnabled)
        }
        .padding()
    }
    
    private var whitelistTab: some View {
        VStack {
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    Text("Ports").font(.headline)
                    List {
                        ForEach(settings.whitelistPorts, id: \.self) { port in
                            HStack {
                                Text(String(port))
                                Spacer()
                                Button(action: { settings.removePortFromWhitelist(port) }) {
                                    Image(systemName: "minus.circle")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    HStack {
                        TextField("Port", text: $newPort)
                            .textFieldStyle(.roundedBorder)
                        Button("Add") {
                            if let p = Int(newPort) {
                                settings.addPortToWhitelist(p)
                                newPort = ""
                            }
                        }
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading) {
                    Text("Processes").font(.headline)
                    List {
                        ForEach(settings.whitelistProcesses, id: \.self) { process in
                            HStack {
                                Text(process)
                                Spacer()
                                Button(action: { settings.removeProcessFromWhitelist(process) }) {
                                    Image(systemName: "minus.circle")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    HStack {
                        TextField("Process Name", text: $newProcess)
                            .textFieldStyle(.roundedBorder)
                        Button("Add") {
                            if !newProcess.isEmpty {
                                settings.addProcessToWhitelist(newProcess)
                                newProcess = ""
                            }
                        }
                    }
                }
            }
        }
        .padding()
    }
}
