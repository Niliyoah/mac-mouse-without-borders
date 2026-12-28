import Foundation
import Darwin

/// Never accept a pairing secret from argv, including for clipboard diagnostics.
func readPairingKey(_ option: String) -> String {
    var key: String?
    if option == "--ask-key" {
        var bytes = [CChar](repeating: 0, count: 1024)
        defer { _ = bytes.withUnsafeMutableBytes { raw in memset_s(raw.baseAddress!, raw.count, 0, raw.count) } }
        let size = bytes.count
        if readpassphrase("Security key: ", &bytes, size, RPP_REQUIRE_TTY) != nil {
            key = String(cString: bytes)
        }
    } else if option == "--key-stdin", isatty(STDIN_FILENO) == 0 {
        key = readLine()
    }
    guard let key, !key.isEmpty else {
        fputs("Use --ask-key in a terminal or pipe a key to --key-stdin. Never pass a key as an argument.\n", stderr)
        exit(1)
    }
    return key
}
