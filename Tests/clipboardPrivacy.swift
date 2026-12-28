import AppKit
import MWBMacClientCore

let board = NSPasteboard.withUniqueName()
defer { board.releaseGlobally() }
let sync = ClipboardSync(pasteboard: board)
var sent = [String]()
sync.onLocalText = { sent.append($0) }
sync.onLocalImage = { _ in fatalError("unexpected thumbnail") }
let item = NSPasteboardItem()
item.setString("file:///example/report.pdf", forType: .fileURL)
item.setString("report.pdf", forType: .string)
board.clearContents()
precondition(board.writeObjects([item]))
precondition(sync.pollLocal() == nil && sent.isEmpty)
board.clearContents()
precondition(board.setString("https://example.invalid/", forType: .string))
precondition(sync.pollLocal() != nil && sent == ["https://example.invalid/"])
print("PASS private pasteboard excludes Finder names and retains text URLs")
