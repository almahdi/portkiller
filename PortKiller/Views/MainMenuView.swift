import SwiftUI
import AppKit

struct MainMenuView: View {
    @StateObject private var viewModel = PortViewModel()
    @Environment(\.openWindow) var openWindow
    
    var body: some View {
        VStack(spacing: 0) {
            header
            
            SearchBar(text: $viewModel.searchText)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            
            Picker("", selection: $viewModel.selectedTab) {
                ForEach(PortViewModel.Tab.allCases, id: \.self) {
                    tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
            
            Divider()
            
            if viewModel.filteredProcesses.isEmpty {
                placeholderContent
            } else {
                listView
            }
            
            Divider()
            
            footer
        }
        .frame(width: 380, height: 500)
        .background(Color(NSColor.windowBackgroundColor))
    }
    
    private var header: some View {
        HStack {
            Image(systemName: "network")
                .font(.title2)
                .foregroundColor(.accentColor)
            Text("PortKiller")
                .font(.title3)
                .fontWeight(.semibold)
            Spacer()
            Button(action: {
                withAnimation {
                    viewModel.refresh()
                }
            }) {
                Image(systemName: "arrow.clockwise")
                    .rotationEffect(.degrees(viewModel.isRefreshing ? 360 : 0))
                    .animation(viewModel.isRefreshing ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: viewModel.isRefreshing)
            }
            .buttonStyle(.plain)
            .help("Refresh Processes")
        }
        .padding(16)
    }
    
    private var listView: some View {
        List {
            ForEach(viewModel.filteredProcesses) {
                process in
                Section(header: ProcessHeader(process: process)) {
                    ForEach(process.ports) {
                        port in
                        PortRow(port: port)
                    }
                }
            }
        }
        .listStyle(.inset)
        .environmentObject(viewModel)
    }
    
    private var placeholderContent: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.largeTitle)
                .foregroundColor(.secondary.opacity(0.5))
            Text(viewModel.searchText.isEmpty ? "No active ports found" : "No results for \"\(viewModel.searchText)\"")
                .foregroundColor(.secondary)
                .font(.body)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    private var footer: some View {
        HStack {
            Button(action: {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                NSApp.activate(ignoringOtherApps: true)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "gearshape")
                    Text("Settings")
                }
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            
            Spacer()
            
            Button("About") {
                openWindow(id: "about")
                NSApp.activate(ignoringOtherApps: true)
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            
            Spacer()
            
            Button("Quit") {
                NSApp.terminate(nil)
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color(NSColor.controlBackgroundColor))
    }
}

struct ProcessHeader: View {
    let process: ProcessInfo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center) {
                Image(systemName: "gearshape.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(process.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("PID: \(process.pid)")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(4)
                
                Spacer()
            }
            
            if let cwd = process.cwd, cwd != "/" {
                HStack(spacing: 4) {
                    Image(systemName: "folder")
                        .font(.caption2)
                    Text(cwd)
                        .font(.caption2)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .foregroundColor(.secondary)
                .help(cwd)
            }
        }
        .padding(.vertical, 8)
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("Search ports or processes...", text: $text)
                .textFieldStyle(.plain)
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        )
    }
}

struct PortRow: View {
    let port: PortInfo
    @EnvironmentObject var viewModel: PortViewModel
    @State private var showingConfirm = false
    
    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(String(port.port))
                        .font(.system(.body, design: .monospaced))
                        .fontWeight(.semibold)
                    
                    Text(port.protocolType)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if !port.state.isEmpty {
                Text(port.state)
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(stateColor(for: port.state).opacity(0.15))
                    .foregroundColor(stateColor(for: port.state))
                    .cornerRadius(6)
            }
            
            Group {
                if showingConfirm {
                    HStack(spacing: 2) {
                        Button(action: {
                            viewModel.killProcess(pid: port.pid)
                            showingConfirm = false
                        }) {
                            Text("Kill")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.red)
                                .cornerRadius(4)
                        }
                        .buttonStyle(.plain)
                        
                        Button(action: {
                            withAnimation {
                                showingConfirm = false
                            }
                        }) {
                            Image(systemName: "xmark")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(4)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(2)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(6)
                } else {
                    Button(action: {
                        withAnimation {
                            showingConfirm = true
                        }
                    }) {
                        Image(systemName: "xmark.circle")
                            .font(.title3)
                            .foregroundColor(.red.opacity(0.8))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(width: 80, alignment: .trailing)
        }
        .padding(.vertical, 6)
    }
    
    private func stateColor(for state: String) -> Color {
        switch state {
        case "LISTEN": return .green
        case "ESTABLISHED": return .blue
        default: return .orange
        }
    }
}