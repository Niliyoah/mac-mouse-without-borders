import Foundation

@main struct PrivacyTests {
    static func main() {
        var count = 1
        var reads = 0
        var sent = [[URL]]()
        let file = URL(fileURLWithPath: "/example/test.txt")
        let watch = FinderFileWatch(changeCount: { count }, files: {
            reads += 1
            return [URL(string: "https://example.invalid/")!, file]
        })
        watch.poll()
        precondition(reads == 0)
        watch.start { sent.append($0) }
        watch.poll()
        precondition(reads == 0)
        count += 1
        watch.poll()
        watch.poll()
        precondition(sent == [[file]])
        watch.stop()
        count += 1
        watch.poll()
        watch.start { sent.append($0) }
        watch.poll()
        precondition(reads == 1)
        count += 1
        watch.poll()
        watch.stop()
        precondition(sent == [[file], [file]])
        let summary = SupportSummary.make(["[协议] authenticated · PRIVATE-PC",
            "[投放带] 收到拖放: PRIVATE-FILE", "10.0.0.1 /Users/PRIVATE/secret PRIVATE-KEY"])
        precondition(summary.contains("Authenticated links: 1") && summary.contains("File drops: 1"))
        for value in ["PRIVATE", "/Users", "10.0.0.1", "secret"] { precondition(!summary.contains(value)) }
        print("PASS opt-in file sync, baseline reset, local URLs only and redacted summary")
    }
}
