import Foundation

/// Common.SkSend assigns one packet ID before writing to all matching sockets.
/// A client shares this gate across its outbound connection and accepted connections.
/// Only packet identities are retained, never key codes, text or pointer positions.
final class RemoteInputGate {
    private let lock = NSLock()
    private var recent = Set<UInt64>()
    private var ring = [UInt64?](repeating: nil, count: 2048)
    private var next = 0
    private var duplicates = 0

    /// Serialize the check *and* delivery so a second socket cannot deliver an up
    /// while the winning socket is still posting the corresponding down.
    /// Returns a sparse diagnostic count for duplicates, not the input data.
    @discardableResult
    func deliver(_ p: DataPacket, localID: UInt32, process: () -> Void) -> Int? {
        guard p.type == .mouse || p.type == .keyboard else {
            process()
            return nil
        }
        guard p.des == localID || p.des == 0xff, p.src != localID else { return nil }
        let identity = UInt64(p.src) << 32 | UInt64(p.id)
        lock.lock()
        defer { lock.unlock() }
        guard recent.insert(identity).inserted else {
            duplicates += 1
            return duplicates == 1 || duplicates % 4096 == 0 ? duplicates : nil
        }
        if let expired = ring[next] { recent.remove(expired) }
        ring[next] = identity
        next = (next + 1) % ring.count
        process()
        return nil
    }
}
