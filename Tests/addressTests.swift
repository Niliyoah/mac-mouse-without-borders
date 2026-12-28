import Foundation
@main struct AddressTests {
    static func main() {
        precondition(DeviceAddress.normalized("  \\\\DESKTOP-01\n") == "DESKTOP-01")
        precondition(DeviceAddress.normalized("[::1]") == "::1")
        precondition(DeviceAddress.port("") == 15101 && DeviceAddress.port("  ") == 15101)
        for s in ["0","1","65536","-1","text"] { precondition(DeviceAddress.port(s) == nil) }
        precondition(DeviceAddress.port(" 15321 ") == 15321)
        var calls = [String]()
        let wifi = DeviceAddress.find("DESKTOP-01", lookup: { candidate in
            calls.append(candidate)
            return candidate.hasSuffix(".local") ? ["192.0.2.10","192.0.2.11"] : []
        }, windows: { _ in fatalError("unnecessary fallback") }, accept: { $0 == "192.0.2.11" })
        precondition(wifi == "192.0.2.11" && calls == ["DESKTOP-01","DESKTOP-01.local"])
        let nb = DeviceAddress.find("MYPC", lookup: { _ in [] }, windows: { name in
            precondition(name == "MYPC")
            return DeviceAddress.netBIOSAddresses("Got response from 192.0.2.15\nIP address of MYPC: 192.0.2.25")
        }, accept: { $0 == "192.0.2.25" })
        precondition(nb == "192.0.2.25")
        precondition(DeviceAddress.netBIOSAddresses("Got response from 192.0.2.15\n192.0.2.25") == ["192.0.2.25"])
        for name in ["192.0.2.42", "fe80::1%en0", "pc.local", "pc.lan", "-t", "   ", "pc:15101", "a/b"] {
            precondition(DeviceAddress.find(name, lookup: { _ in [] }, windows: { _ in fatalError("unexpected lookup") }, accept: { _ in true }) == nil)
        }
        precondition(DeviceAddress.find("MISSING", lookup: { _ in [] }, windows: { _ in [] }, accept: { _ in true }) == nil)
        precondition(DeviceAddress.find("127.0.0.1") { $0 == "127.0.0.1" } == "127.0.0.1")
        precondition(DeviceAddress.find("localhost") { $0 == "127.0.0.1" } == "127.0.0.1")
        print("PASS: hostname, defaults, failed lookups, direct IP, .local and workstation fallback")
    }
}
