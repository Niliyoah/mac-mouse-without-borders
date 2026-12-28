import Foundation

/// Only fixed labels and aggregate counts leave this function. Never copy a raw log substring.
enum SupportSummary {
    static func make(_ lines: [String]) -> String {
        let events = [
            ("Legacy links", "[协议] legacy"),
            ("Authenticated links", "[协议] authenticated"),
            ("Handshake failures", "[握手] 握手未完成"),
            ("Disconnects", "[GUI] 链路断开"),
            ("Reconnects", "[GUI] 链路已恢复"),
            ("Input deduplication notices", "已拦截重复键鼠包"),
            ("Incoming text batches", "已从 Windows 接收文本"),
            ("Incoming images", "已从 Windows 接收图片"),
            ("File drops", "[投放带] 收到拖放"),
            ("Files sent", "[剪贴板] ✓ 已推送 "),
            ("Warnings", "⚠"),
            ("Errors", "✗")
        ]
        return (["MWB for macOS · recent log entries: \(lines.count)"] + events.map { label, marker in
            let count = lines.filter { $0.contains(marker) }.count
            return "\(label): \(count)"
        }).joined(separator: "\n")
    }
}
