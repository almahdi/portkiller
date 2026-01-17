import Foundation

struct PortInfo: Identifiable, Hashable {
    var id: String { "\(port)-\(protocolType)-\(pid)" }
    let port: Int
    let protocolType: String // TCP/UDP
    let state: String // LISTEN, TIME_WAIT, etc.
    let pid: Int
}

struct ProcessInfo: Identifiable, Hashable {
    var id: Int { pid }
    let pid: Int
    let name: String
    var ports: [PortInfo]
    var cwd: String?
}
