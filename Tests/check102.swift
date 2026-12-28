import Foundation
import MWBMacClientCore
let port = UInt16(CommandLine.arguments[2])!
let testHost = ProcessInfo.processInfo.environment["LOCAL_TEST_HOST"] ?? "127.0.0.1"
let key = ProcessInfo.processInfo.environment["LOCAL_TEST_PAIRING"]!
if CommandLine.arguments[1] == "main" {
    let mode = MWBProtocolMode(rawValue: ProcessInfo.processInfo.environment["LOCAL_TEST_MODE"] ?? "") ?? .automatic
    let link = MWBConnection(host: testHost, port: port, securityKey: key, machineName: "LOCALTEST", myID: 2, protocolMode: mode)
    let result = link.connect()
    precondition(link.peerAddress == "127.0.0.1")
    print(result)
    if case .success = result {
        precondition(link.negotiatedProtocol == .legacy)
        for _ in 0..<9 { precondition(link.receiveOne()?.type == .handshakeAck) }
        guard let mouse = link.receiveOne(), mouse.type == .mouse, mouse.mouseX == 120,
              mouse.mouseY == 300, mouse.mouseWheel == -120, mouse.mouseFlags == 0x200,
              let key = link.receiveOne(), key.type == .keyboard, key.keyVk == 65,
              key.keyFlags == 0x101 else { fatalError("wire data mismatch") }
        try! link.send(mouse).get()
        try! link.send(key).get()
        print("mouse and keyboard wire roundtrip OK")
    }
    link.close()
} else {
    let clip = MWBClipboardChannel(port: port, securityKey: key, machineName: "LOCALTEST", myID: 2)
    print(clip.probe(host: testHost))
}
