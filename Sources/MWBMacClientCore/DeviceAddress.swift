import Foundation
import Darwin

/// Name resolution runs on the connection worker, including on every reconnect.
/// Keep user input as the identity; an address is only good for this attempt.
public enum DeviceAddress {
    public static let defaultPort: UInt16 = 15101

    public static func normalized(_ text: String) -> String {
        var host = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if host.hasPrefix("\\\\") { host.removeFirst(2) }
        if host.hasPrefix("[") && host.hasSuffix("]") { host = String(host.dropFirst().dropLast()) }
        return host
    }

    public static func port(_ text: String) -> UInt16? {
        let input = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if input.isEmpty { return defaultPort }
        guard let p = UInt16(input), p > 1 else { return nil }
        return p
    }

    static func addresses(_ name: String) -> [String] {
        var hints = addrinfo()
        hints.ai_family = AF_UNSPEC
        hints.ai_socktype = SOCK_STREAM
        var result: UnsafeMutablePointer<addrinfo>?
        guard getaddrinfo(name, nil, &hints, &result) == 0, let first = result else { return [] }
        defer { freeaddrinfo(first) }
        var found = [String]()
        var next: UnsafeMutablePointer<addrinfo>? = first
        while let entry = next?.pointee {
            next = entry.ai_next
            var buf = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            if getnameinfo(entry.ai_addr, entry.ai_addrlen, &buf, socklen_t(buf.count),
                           nil, 0, NI_NUMERICHOST) == 0 {
                found.append(String(cString: buf))
            }
        }
        return found
    }

    static func netBIOSAddresses(_ output: String) -> [String] {
        // A WINS responder may be different from the workstation it resolves.
        let lines = output.split(whereSeparator: { $0.isNewline }).filter {
            !$0.lowercased().contains("got response from")
        }
        return lines.joined(separator: " ").split(whereSeparator: { !$0.isNumber && $0 != "." }).compactMap {
            let token = String($0)
            var ip = in_addr()
            guard inet_pton(AF_INET, token, &ip) == 1 else { return nil }
            let raw = UInt32(bigEndian: ip.s_addr)
            guard raw > 0, raw >> 24 < 224 else { return nil }
            return token
        }
    }

    // Single workstation name only. No shell, subnet enumeration or shared secret.
    private static func workstation(_ name: String) -> [String] {
        let job = Process(), out = Pipe()
        job.executableURL = URL(fileURLWithPath: "/usr/bin/smbutil")
        job.arguments = ["lookup", "-t", "0", name.uppercased()]
        job.environment = ["LC_ALL": "C", "PATH": "/usr/bin:/bin"]
        job.standardInput = FileHandle.nullDevice
        job.standardOutput = out
        job.standardError = FileHandle.nullDevice
        let ended = DispatchSemaphore(value: 0)
        job.terminationHandler = { _ in ended.signal() }
        do { try job.run() } catch { return [] }
        guard ended.wait(timeout: .now() + 2.5) == .success else {
            if job.isRunning { job.terminate() }
            return []
        }
        guard job.terminationStatus == 0 else { return [] }
        let data = out.fileHandleForReading.readDataToEndOfFile()
        return netBIOSAddresses(String(decoding: data, as: UTF8.self))
    }

    // Try the next naming method only if the current one cannot establish TCP.
    static func find(_ text: String, lookup: (String) -> [String] = addresses,
                     windows: (String) -> [String] = workstation,
                     accept: (String) -> Bool) -> String? {
        let name = normalized(text)
        guard !name.isEmpty, name.utf8.count <= 253, !name.utf8.contains(0) else { return nil }
        var tried = Set<String>()
        func attempt(_ candidates: [String]) -> String? {
            for address in candidates where tried.insert(address).inserted {
                if accept(address) { return address }
            }
            return nil
        }
        if let hit = attempt(lookup(name)) { return hit }
        guard !name.contains("."), !name.contains(":"), name.utf8.count <= 63,
              name.lowercased() != "localhost", !name.allSatisfy({ $0.isNumber }),
              !name.hasPrefix("-"), name.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" })
        else { return nil }
        if let hit = attempt(lookup(name + ".local")) { return hit }
        guard name.utf8.count <= 15, name.utf8.allSatisfy({ $0 < 128 }) else { return nil }
        return attempt(windows(name))
    }
}
