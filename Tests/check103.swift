// Loopback only. The test never starts input capture or dispatches received events.
import Foundation
import MWBMacClientCore
import Darwin

let scenario = CommandLine.arguments[1]
let port = UInt16(CommandLine.arguments[2])!
let secret = ProcessInfo.processInfo.environment["LOCAL_TEST_PAIRING"]!
let host = "127.0.0.1"
let mode: MWBProtocolMode = scenario == "forcedLegacy" ? .legacy :
    (scenario == "forcedModern" ? .authenticated : .automatic)
let suite = "org.mwbmac.tests." + UUID().uuidString
let defaults = UserDefaults(suiteName: suite)!
defer { defaults.removePersistentDomain(forName: suite) }
func makeLink() -> MWBConnection {
    MWBConnection(host: host, port: port, securityKey: secret, machineName: "LOCALTEST",
                  myID: 2, protocolMode: mode, protocolDefaults: defaults)
}
if scenario == "upgrade" {
    defaults.set([host: "legacy"], forKey: "verifiedMWBProtocols.v1")
}
let link = makeLink()
defer { link.close() }
if scenario == "return" {
    let fd = socket(AF_INET, SOCK_STREAM, 0)
    var a = sockaddr_in()
    a.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
    a.sin_family = sa_family_t(AF_INET)
    a.sin_addr.s_addr = inet_addr(host)
    func address(_ work: (UnsafeMutablePointer<sockaddr>) -> Int32) -> Int32 {
        withUnsafeMutablePointer(to: &a) { $0.withMemoryRebound(to: sockaddr.self, capacity: 1, work) }
    }
    var n = socklen_t(MemoryLayout<sockaddr_in>.size)
    precondition(address { Darwin.bind(fd, $0, n) } == 0 && listen(fd, 1) == 0)
    precondition(address { getsockname(fd, $0, &n) } == 0)
    print(UInt16(bigEndian: a.sin_port))
    fflush(stdout)
    let peer = accept(fd, nil, nil)
    Darwin.close(fd)
    precondition(peer >= 0)
    try link.attach(fd: peer).get()
    try link.establishSession().get()
} else {
    let result = link.connect()
    if ["wrongKey", "unknown", "forcedLegacy", "wrongChannel", "sameRole", "badIdentity"].contains(scenario) {
        guard case .failure(.handshakeFailed) = result, link.negotiatedProtocol == nil,
              defaults.object(forKey: "verifiedMWBProtocols.v1") == nil else { fatalError("invalid handshake accepted") }
        exit(0)
    }
    try result.get()
}
precondition(link.negotiatedProtocol == .authenticated && link.verifiedPeerName == "WINTEST")
switch scenario {
case "incomingPush", "incomingPull":
    let channel = MWBClipboardChannel(port: 0, securityKey: secret, machineName: "LOCALTEST",
                                      myID: 2, linkedTo: link)
    defer { channel.stop() }
    let done = DispatchSemaphore(value: 0)
    let expected = (0..<70003).map { UInt8(truncatingIfNeeded: $0) }
    if scenario == "incomingPull" {
        channel.pendingClipboardPayload = .textWire(expected)
        channel.onLog = { if $0.contains("已推送剪贴板载荷") { done.signal() } }
    } else {
        channel.onPayloadReceived = { payload in
            guard case .textWire(let bytes) = payload, bytes == expected else { fatalError("bad payload") }
            done.signal()
        }
    }
    precondition(channel.startListener(loopbackOnly: true))
    print(channel.listeningPort!)
    fflush(stdout)
    precondition(done.wait(timeout: .now() + 6) == .success)
case "main", "return", "forcedModern", "upgrade":
    precondition(defaults.dictionary(forKey: "verifiedMWBProtocols.v1")?[host] as? String == "authenticated")
    for expected in [PackageType.mouse, .keyboard] {
        guard let p = link.receiveOne(), p.type == expected else { fatalError("missing packet") }
        try link.send(p).get()
    }
case "remember":
    link.close()
    let replacement = makeLink()
    var issue: String?
    replacement.onProtocolIssue = { issue = $0 }
    guard case .failure = replacement.connect(), issue?.contains("降级") == true else {
        fatalError("automatic downgrade accepted")
    }
case "push", "fetch", "truncated", "mismatchedPeer", "file":
    let channel = MWBClipboardChannel(port: port, securityKey: secret, machineName: "LOCALTEST",
                                      myID: 2, linkedTo: link)
    let expected = (0..<70003).map { UInt8(truncatingIfNeeded: $0) }
    if scenario == "push" {
        channel.pendingClipboardPayload = .textWire(expected)
        let count = try channel.pushClipboardPayload(to: host).get()
        precondition(count == expected.count)
    } else if scenario == "file" {
        let file = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
            .appendingPathComponent("image-" + UUID().uuidString + ".bin")
        try Data(expected).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        channel.stagedFile = file
        let count = try channel.pushStagedFile(to: host).get()
        precondition(count == expected.count)
    } else {
        let result = channel.fetchPayload(from: host)
        if scenario == "fetch" {
            guard case .success(.textWire(let bytes)) = result, bytes == expected else {
                fatalError("clipboard payload mismatch")
            }
        } else if case .success = result { fatalError("unverified clipboard accepted") }
    }
default: fatalError("unknown case")
}
