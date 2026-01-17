import Foundation

class ProcessService {
    static let shared = ProcessService()
    
    func fetchProcesses() -> [ProcessInfo] {
        let output = runLsof()
        var processes = parseLsof(output)
        
        let pids = processes.map { $0.pid }
        if !pids.isEmpty {
            let cwds = fetchCWDs(for: pids)
            for i in 0..<processes.count {
                if let cwd = cwds[processes[i].pid] {
                    processes[i].cwd = cwd
                }
            }
        }
        
        return processes
    }
    
    private func runLsof() -> String {
        let task = Process()
        let pipe = Pipe()
        
        task.standardOutput = pipe
        task.standardError = Pipe() // Ignore stderr
        task.arguments = ["-i", "-P", "-n"]
        task.launchPath = "/usr/sbin/lsof"
        
        do {
            try task.run()
        } catch {
            return ""
        }
        
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8) ?? ""
    }
    
    func parseLsof(_ output: String) -> [ProcessInfo] {
        var processMap: [Int: ProcessInfo] = [:]
        let currentUser = NSUserName()
        
        let lines = output.components(separatedBy: .newlines)
        // Skip header
        guard lines.count > 1 else { return [] }
        
        for line in lines.dropFirst() {
            let parts = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            guard parts.count >= 9 else { continue }
            
            let user = parts[2]
            if user != currentUser { continue }
            
            let name = parts[0]
            guard let pid = Int(parts[1]) else { continue }
            let protocolType = parts[7]
            let addressInfo = parts[8]
            
            // Extract port from addressInfo (e.g., "*:5000" or "127.0.0.1:8080")
            let portParts = addressInfo.components(separatedBy: ":")
            guard let portString = portParts.last, let port = Int(portString) else { continue }
            
            // Extract state if present (e.g., "(LISTEN)")
            var state = ""
            if parts.count > 9 {
                state = parts[9].replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
            }
            
            let portInfo = PortInfo(port: port, protocolType: protocolType, state: state, pid: pid)
            
            if var existingProcess = processMap[pid] {
                if !existingProcess.ports.contains(where: { $0.port == port && $0.protocolType == protocolType }) {
                    existingProcess.ports.append(portInfo)
                    processMap[pid] = existingProcess
                }
            } else {
                processMap[pid] = ProcessInfo(pid: pid, name: name, ports: [portInfo], cwd: nil)
            }
        }
        
        return Array(processMap.values).sorted { $0.name.lowercased() < $1.name.lowercased() }
    }
    
    private func fetchCWDs(for pids: [Int]) -> [Int: String] {
        let task = Process()
        let pipe = Pipe()
        
        task.standardOutput = pipe
        task.standardError = Pipe()
        // -p pid1,pid2,... -d cwd -a -F n
        let pidList = pids.map { String($0) }.joined(separator: ",")
        task.arguments = ["-p", pidList, "-d", "cwd", "-a", "-F", "n"]
        task.launchPath = "/usr/sbin/lsof"
        
        do {
            try task.run()
        } catch {
            return [:]
        }
        
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: data, encoding: .utf8) else { return [:] }
        
        var result: [Int: String] = [:]
        var currentPid: Int?
        
        let lines = output.components(separatedBy: .newlines)
        for line in lines {
            if line.hasPrefix("p") {
                currentPid = Int(line.dropFirst())
            } else if line.hasPrefix("n") && currentPid != nil {
                result[currentPid!] = String(line.dropFirst())
                currentPid = nil
            }
        }
        
        return result
    }
    
    func killProcess(pid: Int) -> Bool {
        let task = Process()
        task.launchPath = "/bin/kill"
        task.arguments = ["-9", String(pid)]
        
        do {
            try task.run()
            task.waitUntilExit()
            return task.terminationStatus == 0
        } catch {
            return false
        }
    }
}
