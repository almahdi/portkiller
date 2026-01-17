import Foundation

// Mock data based on real lsof output
var mockLsofOutput: String {
    let user = NSUserName()
    return """
COMMAND     PID USER   FD   TYPE             DEVICE SIZE/OFF NODE NAME
ControlCe   646  \(user)   21u  IPv4 0x76b2e1f24300329b      0t0  TCP *:5000 (LISTEN)
ControlCe   646  \(user)   22u  IPv6 0x76b2e1f2162983db      0t0  TCP *:5000 (LISTEN)
node      12345  \(user)   15u  IPv4 0x76b2e1f24300329b      0t0  TCP 127.0.0.1:3000 (LISTEN)
python    23456  \(user)    5u  IPv4 0x76b2e1f24300329b      0t0  UDP *:8080
"""
}

@main
struct TestRunner {
    static func main() {
        testParseLsof()
    }
}

func testParseLsof() {
    let service = ProcessService.shared
    let processes = service.parseLsof(mockLsofOutput)
    
    assert(processes.count == 3, "Should find 3 processes")
    
    guard let controlCenter = processes.first(where: { $0.pid == 646 }) else {
        print("Test failed: Could not find ControlCenter process")
        exit(1)
    }
    assert(controlCenter.name == "ControlCe")
    assert(controlCenter.ports.count == 1, "Should have 1 unique port (5000)")
    assert(controlCenter.ports[0].port == 5000)
    assert(controlCenter.ports[0].state == "LISTEN")
    
    guard let node = processes.first(where: { $0.pid == 12345 }) else {
        print("Test failed: Could not find node process")
        exit(1)
    }
    assert(node.ports[0].port == 3000)
    
    guard let python = processes.first(where: { $0.pid == 23456 }) else {
        print("Test failed: Could not find python process")
        exit(1)
    }
    assert(python.ports[0].port == 8080)
    assert(python.ports[0].protocolType == "UDP")
    
    print("testParseLsof passed!")
}
