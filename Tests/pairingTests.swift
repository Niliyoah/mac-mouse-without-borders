import Foundation

@main struct PairingTests {
    static func main() throws {
        if CommandLine.arguments.count == 3 {
            guard CommandLine.arguments[1] == "--check",
                  let id = UUID(uuidString: CommandLine.arguments[2]) else {
                fatalError("Invalid fixture ID")
            }
            let item = try store(id).read()
            precondition(item?.host == "PC-TEST" && item?.key.count == 36)
            return
        }
        let first = Pairing(host: "PC-TEST", port: 15101, key: UUID().uuidString)
        let next = Pairing(host: first.host, port: first.port, key: UUID().uuidString)
        precondition(first.matches(host: "pc-test", port: 15101))
        precondition(!first.matches(host: "OTHER", port: 15101))
        precondition(!first.matches(host: first.host, port: 15102))
        precondition(!first.matches(host: first.host, port: nil))
        precondition(!Pairing(host: first.host, port: 15101, key: "").matches(host: first.host, port: 15101))
        precondition(first.launchAction(host: "PC-TEST", port: 15101, autoConnect: true) == .connect)
        precondition(first.launchAction(host: "pc-test", port: 15101, autoConnect: false) == .fill)
        precondition(first.launchAction(host: "OTHER", port: 15101, autoConnect: true) == .ignore)
        precondition(!first.canSave(verified: false, host: first.host, port: first.port, key: first.key))
        precondition(!first.canSave(verified: true, host: first.host, port: first.port, key: next.key))
        precondition(first.canSave(verified: true, host: first.host, port: first.port, key: first.key))
        print("PASS verified pairing, auto-connect, manual fill and destination mismatch")
        guard ProcessInfo.processInfo.environment["MWB_TEST_KEYCHAIN"] == "1" else { return }

        // Isolate each run from the app, even if the test is interrupted.
        let id = UUID()
        let vault = store(id)
        let initial = try vault.read()
        precondition(initial == nil)
        defer { try? vault.remove() }
        try vault.save(first)
        let saved = try vault.read()
        precondition(saved == first)
        let child = Process()
        child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        child.arguments = ["--check", id.uuidString]
        try child.run()
        child.waitUntilExit()
        precondition(child.terminationStatus == 0)
        try vault.save(next)
        let updated = try vault.read()
        precondition(updated == next)
        try vault.remove()
        let deleted = try vault.read()
        precondition(deleted == nil)
        try vault.remove()
        print("PASS isolated Keychain add, new process read, update and delete")
    }

    static func store(_ id: UUID) -> PairingKeychain {
        PairingKeychain(service: "org.mwbmac.client.tests." + id.uuidString)
    }
}
