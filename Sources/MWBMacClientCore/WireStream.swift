// Wire formats from PowerToys v0.102.3290 (Encryption.cs) and v0.103.3551
// (AuthenticatedStream.cs). See LICENSES/PowerToys.txt.
import Foundation
import CryptoKit

public enum MWBProtocolMode: String, CaseIterable {
    case automatic, legacy, authenticated
}

enum WireError: Error {
    case unsupportedVersion, modeMismatch, downgrade, invalidHello
    case invalidRecord, invalidIdentity, endOfStream
}

/// One instance per TCP connection. The socket owner serializes writes and
/// has one reader. Never retry a second protocol on an authentication error.
final class WireStream {
    typealias Read = (Int) throws -> [UInt8]
    typealias Write = ([UInt8]) throws -> Void
    private enum Channel {
        case legacy(CBCContext, CBCContext)
        case authenticated(AuthenticatedRecords)
    }
    private let channel: Channel
    private init(_ channel: Channel) { self.channel = channel }
    var mode: MWBProtocolMode {
        if case .legacy = channel { return .legacy }
        return .authenticated
    }

    static func open(prefix: [UInt8], mode: MWBProtocolMode, previous: MWBProtocolMode?,
                     client: Bool, clipboard: Bool, key: String,
                     read: Read, write: Write) throws -> WireStream {
        guard prefix.count == 4, !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            else { throw WireError.invalidHello }
        // Both supported PowerToys versions write first. Reuse the four
        // consumed bytes on this socket, including on fragmented TCP reads.
        if prefix.starts(with: [0x4d, 0x57, 0x42]) {
            guard prefix[3] == 1 else { throw WireError.unsupportedVersion }
            guard mode != .legacy else { throw WireError.modeMismatch }
            let records = try AuthenticatedRecords(prefix: prefix, client: client,
                                                   clipboard: clipboard, key: key,
                                                   read: read, write: write)
            return WireStream(.authenticated(records))
        }
        guard mode != .authenticated else { throw WireError.modeMismatch }
        guard mode != .automatic || previous != .authenticated else { throw WireError.downgrade }
        // Random bytes are only a legacy candidate. The message handshake
        // must still verify the peer before the choice can be remembered.
        let theirHeader = prefix + (try read(MWBCrypto.headerSize - prefix.count))
        let header = try MWBCrypto.newHeader()
        let enc = try MWBCrypto.stream(securityKey: key, header: header)
        try write(header)
        try write(enc.encrypt(MWBCrypto.randomBytes(16)).get())
        let dec = try MWBCrypto.stream(securityKey: key, header: theirHeader)
        _ = try dec.decrypt(read(16)).get()
        return WireStream(.legacy(enc, dec))
    }

    func seal(_ bytes: [UInt8]) throws -> [UInt8] {
        switch channel {
        case .legacy(let enc, _):
            let pad = (16 - bytes.count % 16) % 16
            if pad == 0 { return try enc.encrypt(bytes).get() }
            return try enc.encrypt(bytes + [UInt8](repeating: 0, count: pad)).get()
        case .authenticated(let records):
            var result = [UInt8]()
            for i in stride(from: 0, to: bytes.count, by: AuthenticatedRecords.limit) {
                let end = min(i + AuthenticatedRecords.limit, bytes.count)
                result += try records.seal(Data(bytes[i..<end]))
            }
            return result
        }
    }

    func readExactly(_ count: Int, read: Read) throws -> [UInt8] {
        switch channel {
        case .legacy(_, let dec):
            let aligned = (count + 15) / 16 * 16
            let bytes = try dec.decrypt(read(aligned)).get()
            return aligned == count ? bytes : Array(bytes.prefix(count))
        case .authenticated(let records):
            return try records.readExactly(count, read: read)
        }
    }

    func finishWriting(write: Write) throws {
        if case .authenticated(let records) = channel { try write(records.seal(Data())) }
    }

    func requireEnd(read: Read) throws {
        if case .authenticated(let records) = channel { try records.requireEnd(read: read) }
    }
}

private final class AuthenticatedRecords {
    static let limit = 16 * 1024
    private let writer: SymmetricKey
    private let reader: SymmetricKey
    private var sent: UInt32 = 0
    private var received: UInt32 = 0
    private var pending = Data()
    private var finished = false

    init(prefix: [UInt8], client: Bool, clipboard: Bool, key: String,
         read: WireStream.Read, write: WireStream.Write) throws {
        let remote = prefix + (try read(34))
        let purpose: UInt8 = clipboard ? 1 : 0
        guard remote.count == 38, remote[4] == purpose, remote[5] == (client ? 0 : 1)
            else { throw WireError.invalidHello }
        let local = prefix + [purpose, client ? UInt8(1) : UInt8(0)] + (try MWBCrypto.newHeader())
        try write(local)
        let transcript = client ? local + remote : remote + local
        var material = try MWBCrypto.deriveKey(securityKey: key, salt: transcript, outputSize: 64).get()
        defer { material.resetBytes(in: 0..<material.count) }
        let upstream = SymmetricKey(data: Data(material.prefix(32)))
        let downstream = SymmetricKey(data: Data(material.suffix(32)))
        writer = client ? upstream : downstream
        reader = client ? downstream : upstream
        // Sequence zero is mutual confirmation, distinct from clipboard EOF.
        try write(seal(Data()))
        guard try readRecord(read).isEmpty else { throw WireError.invalidRecord }
    }

    private static func nonce(_ sequence: inout UInt32) throws -> AES.GCM.Nonce {
        guard sequence != UInt32.max else { throw WireError.invalidRecord }
        var value = sequence.bigEndian
        sequence += 1
        var bytes = Data(repeating: 0, count: 8)
        withUnsafeBytes(of: &value) { bytes.append(contentsOf: $0) }
        return try AES.GCM.Nonce(data: bytes)
    }

    func seal(_ bytes: Data) throws -> [UInt8] {
        guard bytes.count <= Self.limit else { throw WireError.invalidRecord }
        let header = [UInt8(bytes.count >> 8), UInt8(truncatingIfNeeded: bytes.count)]
        let box = try AES.GCM.seal(bytes, using: writer, nonce: Self.nonce(&sent), authenticating: header)
        return header + box.ciphertext + box.tag
    }

    private func readRecord(_ read: WireStream.Read) throws -> Data {
        let header = try read(2)
        let length = Int(header[0]) * 256 + Int(header[1])
        guard length <= Self.limit else { throw WireError.invalidRecord }
        let body = try read(length + 16)
        let box = try AES.GCM.SealedBox(nonce: Self.nonce(&received),
                                        ciphertext: body.prefix(length), tag: body.suffix(16))
        return try AES.GCM.open(box, using: reader, authenticating: header)
    }

    // The peer may split a frame across records or coalesce several frames.
    func readExactly(_ count: Int, read: WireStream.Read) throws -> [UInt8] {
        guard !finished else { throw WireError.endOfStream }
        while pending.count < count {
            let record = try readRecord(read)
            guard !record.isEmpty else {
                finished = true
                throw WireError.endOfStream
            }
            pending.append(record)
        }
        defer { pending.removeFirst(count) }
        return Array(pending.prefix(count))
    }

    func requireEnd(read: WireStream.Read) throws {
        guard pending.isEmpty, !finished, try readRecord(read).isEmpty else { throw WireError.invalidRecord }
        finished = true
    }
}
