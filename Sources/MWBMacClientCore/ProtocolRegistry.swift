import Foundation

/// Shared by the outgoing link, return listener and clipboard for one client.
/// Persist protocol choices only, never credentials or unauthenticated guesses.
final class ProtocolRegistry {
    let mode: MWBProtocolMode
    private let defaults: UserDefaults?
    private let lock = NSLock()
    private var history: [String: String]
    private static let key = "verifiedMWBProtocols.v1"
    private struct Peer {
        weak var link: MWBConnection?
        let id: UInt32
        let name: String
        let mode: MWBProtocolMode
    }
    private var peers: [Peer] = []

    init(mode: MWBProtocolMode = .automatic, defaults: UserDefaults? = nil) {
        self.mode = mode
        self.defaults = defaults
        self.history = defaults?.dictionary(forKey: Self.key) as? [String: String] ?? [:]
    }

    func previous(_ host: String) -> MWBProtocolMode? {
        lock.lock(); defer { lock.unlock() }
        return history[host.lowercased()].flatMap(MWBProtocolMode.init(rawValue:))
    }

    func register(_ link: MWBConnection, id: UInt32, name: String, negotiated: MWBProtocolMode) throws {
        let aliases = [link.host, link.peerAddress ?? "", name].filter { !$0.isEmpty }.map { $0.lowercased() }
        lock.lock(); defer { lock.unlock() }
        if mode == .automatic, negotiated == .legacy,
           aliases.contains(where: { history[$0] == MWBProtocolMode.authenticated.rawValue }) {
            throw WireError.downgrade
        }
        peers.removeAll { $0.link == nil || $0.link === link }
        peers.append(Peer(link: link, id: id, name: name, mode: negotiated))
        for alias in aliases { history[alias] = negotiated.rawValue }
        defaults?.set(history, forKey: Self.key)
    }

    func remove(_ link: MWBConnection) {
        lock.lock(); defer { lock.unlock() }
        peers.removeAll { $0.link == nil || $0.link === link }
    }

    func hasPeer(id: UInt32, name: String, mode: MWBProtocolMode) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return peers.contains {
            $0.id == id && $0.mode == mode && $0.link?.closed == false &&
                $0.name.caseInsensitiveCompare(name) == .orderedSame
        }
    }
}
