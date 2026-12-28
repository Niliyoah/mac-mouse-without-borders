import Foundation
import Security

/// One verified pairing. Store the destination together with the key, so editing
/// the device field cannot silently redirect automatic login on the next launch.
struct Pairing: Codable, Equatable {
    let host: String
    let port: UInt16
    let key: String

    enum LaunchAction { case ignore, fill, connect }

    func launchAction(host: String, port: UInt16?, autoConnect: Bool) -> LaunchAction {
        guard matches(host: host, port: port) else { return .ignore }
        return autoConnect ? .connect : .fill
    }

    func canSave(verified: Bool, host: String, port: UInt16?, key: String) -> Bool {
        verified && matches(host: host, port: port) && self.key == key
    }

    func matches(host: String, port: UInt16?) -> Bool {
        !host.isEmpty && !key.isEmpty && self.port == port
            && self.host.caseInsensitiveCompare(host) == .orderedSame
    }
}

/// Use the login keychain supported by locally signed macOS apps.
/// Only the value data contains the host, port and security key.
struct PairingKeychain {
    let service: String
    init(service: String = "org.mwbmac.client.pairing") {
        self.service = service
    }

    private var query: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: "last-verified-pairing"]
    }

    struct Failure: Error { let status: OSStatus }

    func read() throws -> Pairing? {
        var request = query
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = item as? Data else {
            throw Failure(status: status)
        }
        return try JSONDecoder().decode(Pairing.self, from: data)
    }

    func save(_ pairing: Pairing) throws {
        let data = try JSONEncoder().encode(pairing)
        let attributes = [kSecValueData as String: data]
        var status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var request = query
            request[kSecValueData as String] = data
            request[kSecAttrLabel as String] = "无界鼠标 · Mouse Without Borders"
            status = SecItemAdd(request as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw Failure(status: status) }
    }

    func remove() throws {
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw Failure(status: status)
        }
    }
}
