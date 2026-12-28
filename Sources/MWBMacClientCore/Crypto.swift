// PowerToys v0.102.3290, Core/Encryption.cs. Both directions use independent headers.
import Foundation
import CommonCrypto

public enum MWBCryptoError: Error {
    case pbkdf2Failed
    case aesFailed
    case invalidKeySize
    case magicMismatch
    case checksumMismatch
}

public enum MWBCrypto {
    public static let keySize = 32
    public static let blockSize = 16
    public static let headerSize = 32
    public static let iterations = 100_000
    public static let prf = CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA512)

    public static func newHeader() throws -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: headerSize)
        guard SecRandomCopyBytes(kSecRandomDefault, headerSize, &bytes) == errSecSuccess else {
            throw MWBCryptoError.aesFailed
        }
        return bytes
    }

    public static func stream(securityKey: String, header: [UInt8]) throws -> CBCContext {
        guard header.count == headerSize,
              !securityKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw MWBCryptoError.invalidKeySize
        }
        let key = try deriveKey(securityKey: securityKey, salt: Array(header.prefix(16))).get()
        return CBCContext(key: key, iv: Array(header.suffix(16)))
    }

    public static func deriveKey(securityKey: String, salt: [UInt8],
                                 iterations: Int = MWBCrypto.iterations, outputSize: Int = MWBCrypto.keySize) -> Result<[UInt8], MWBCryptoError> {
        let pw = Data(securityKey.utf8)
        guard (outputSize == 32 || outputSize == 64), !salt.isEmpty, !pw.isEmpty else { return .failure(.aesFailed) }

        var derived = [UInt8](repeating: 0, count: outputSize)
        let status = pw.withUnsafeBytes { pwPtr -> Int32 in
            salt.withUnsafeBytes { saltPtr -> Int32 in
                CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    pwPtr.baseAddress!.assumingMemoryBound(to: CChar.self),
                    pw.count,
                    saltPtr.baseAddress!.assumingMemoryBound(to: UInt8.self),
                    salt.count,
                    prf,
                    UInt32(iterations),
                    &derived,
                    derived.count
                )
            }
        }
        return status == kCCSuccess ? .success(derived) : .failure(.pbkdf2Failed)
    }

    // MARK: - Magic / Checksum

    /// byte2..3 上的 16 位小端魔数。
    public static func readMagic(_ buf: [UInt8]) -> UInt16 {
        guard buf.count >= 4 else { return 0 }
        return UInt16(buf[2]) | (UInt16(buf[3]) << 8)
    }

    /// 仅校验 checksum，不校验 magic —— 用于在未知 magic 时识别合法包。
    public static func checksumValid(_ buf: [UInt8]) -> Bool {
        guard buf.count >= 32 else { return false }
        var checksum: UInt8 = 0
        for i in 2..<32 { checksum = checksum &+ buf[i] }
        return buf[1] == checksum
    }

    // This count is independent of the encryption key derivation cost.
    public static func get24BitHash(_ key: String, iterations: Int = 50_000) -> UInt32 {
        guard !key.isEmpty else { return 0 }
        var buf = [UInt8](repeating: 0, count: 32)
        for (i, unit) in key.utf16.prefix(32).enumerated() { buf[i] = UInt8(truncatingIfNeeded: unit) }

        var hash = sha512(buf)
        for _ in 0..<iterations {
            hash = sha512(hash)
        }
        let h0 = UInt32(hash[0])
        let h1 = UInt32(hash[1])
        let hLast = UInt32(hash[hash.count - 1])
        let h2 = UInt32(hash[2])
        return (h0 << 23) &+ (h1 << 16) &+ (hLast << 8) &+ h2
    }

    /// 填充魔数(byte2..3, 小端)与校验和(byte1)。buf 至少 32 字节。
    public static func stampPacket(_ buf: inout [UInt8], magic: UInt16) {
        buf[2] = UInt8(magic & 0xFF)
        buf[3] = UInt8((magic >> 8) & 0xFF)
        var checksum: UInt8 = 0
        for i in 2..<32 { checksum = checksum &+ buf[i] }
        buf[1] = checksum
    }

    /// 校验魔数与校验和。两者都必须通过（对端强校验 magic）。
    public static func validatePacket(_ buf: [UInt8], magic: UInt16) -> Bool {
        guard buf.count >= 32 else { return false }
        guard readMagic(buf) == magic else { return false }
        return checksumValid(buf)
    }

    /// 校验后清零 byte1..3（便于解析）。
    public static func clearStamp(_ buf: inout [UInt8]) {
        buf[1] = 0
        buf[2] = 0
        buf[3] = 0
    }

    /// 生成随机字节（用于 dummy 预热块 / 握手挑战）。
    public static func randomBytes(_ count: Int) -> [UInt8] {
        var b = [UInt8](repeating: 0, count: count)
        _ = SecRandomCopyBytes(kSecRandomDefault, count, &b)
        return b
    }

    // MARK: - SHA512 工具

    private static func sha512(_ data: [UInt8]) -> [UInt8] {
        var out = [UInt8](repeating: 0, count: Int(CC_SHA512_DIGEST_LENGTH))
        data.withUnsafeBytes { ptr in
            out.withUnsafeMutableBytes { outPtr in
                _ = CC_SHA512(ptr.baseAddress, CC_LONG(data.count),
                              outPtr.bindMemory(to: UInt8.self).baseAddress)
            }
        }
        return out
    }
}

/// 维护 AES-256-CBC 链式状态的加/解密器。key/iv 在整条连接上固定，链状态跨调用连续。
public final class CBCContext {
    private let key: [UInt8]
    private var chainIV: [UInt8]

    public init(key: [UInt8], iv: [UInt8]) {
        self.key = key
        self.chainIV = iv
    }

    public func encrypt(_ data: [UInt8]) -> Result<[UInt8], MWBCryptoError> {
        guard data.count % MWBCrypto.blockSize == 0 else { return .failure(.aesFailed) }
        var out = [UInt8](repeating: 0, count: data.count)
        var i = 0
        while i < data.count {
            let block = Array(data[i..<i + MWBCrypto.blockSize])
            let xored = (0..<MWBCrypto.blockSize).map { block[$0] ^ chainIV[$0] }
            switch CBCContext.aes256ECB(xored, key: key, encrypt: true) {
            case .success(let enc):
                for j in 0..<MWBCrypto.blockSize { out[i + j] = enc[j] }
                chainIV = enc
            case .failure(let e): return .failure(e)
            }
            i += MWBCrypto.blockSize
        }
        return .success(out)
    }

    public func decrypt(_ data: [UInt8]) -> Result<[UInt8], MWBCryptoError> {
        guard data.count % MWBCrypto.blockSize == 0 else { return .failure(.aesFailed) }
        var out = [UInt8](repeating: 0, count: data.count)
        var i = 0
        while i < data.count {
            let block = Array(data[i..<i + MWBCrypto.blockSize])
            switch CBCContext.aes256ECB(block, key: key, encrypt: false) {
            case .success(let dec):
                let xored = (0..<MWBCrypto.blockSize).map { dec[$0] ^ chainIV[$0] }
                for j in 0..<MWBCrypto.blockSize { out[i + j] = xored[j] }
            case .failure(let e): return .failure(e)
            }
            chainIV = block // 解密时下一轮 IV = 当前密文块
            i += MWBCrypto.blockSize
        }
        return .success(out)
    }

    // 单块 ECB（内部使用）
    private static func aes256ECB(_ block: [UInt8], key: [UInt8], encrypt: Bool) -> Result<[UInt8], MWBCryptoError> {
        guard key.count == MWBCrypto.keySize, block.count == MWBCrypto.blockSize else { return .failure(.invalidKeySize) }
        var out = [UInt8](repeating: 0, count: MWBCrypto.blockSize)
        let status = key.withUnsafeBytes { keyPtr -> Int32 in
            block.withUnsafeBytes { blkPtr -> Int32 in
                CCCrypt(
                    encrypt ? UInt32(kCCEncrypt) : UInt32(kCCDecrypt),
                    UInt32(kCCAlgorithmAES),
                    UInt32(kCCOptionECBMode),
                    keyPtr.baseAddress!, key.count,
                    nil,
                    blkPtr.baseAddress!, block.count,
                    &out, out.count,
                    nil
                )
            }
        }
        return status == kCCSuccess ? .success(out) : .failure(.aesFailed)
    }
}
