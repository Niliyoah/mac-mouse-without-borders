import AppKit

/// A fresh baseline for every opt-in and connection. All calls run on the main queue.
final class FinderFileWatch {
    private var timer: Timer?
    private var baseline: Int?
    private let changeCount: () -> Int
    private let files: () -> [URL]
    private var send: (([URL]) -> Void)?

    init(changeCount: @escaping () -> Int = { NSPasteboard.general.changeCount },
         files: @escaping () -> [URL] = {
             NSPasteboard.general.readObjects(forClasses: [NSURL.self],
                 options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
         }) {
        self.changeCount = changeCount
        self.files = files
    }

    func start(send: @escaping ([URL]) -> Void) {
        stop()
        baseline = changeCount()
        self.send = send
        timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] t in
            guard let self else { t.invalidate(); return }
            self.poll()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        send = nil
        baseline = nil
    }

    func poll() {
        guard let send else { return }
        let value = changeCount()
        guard value != baseline else { return }
        baseline = value
        let urls = files().filter { $0.isFileURL }
        guard !urls.isEmpty, value == changeCount() else { return }
        send(urls)
    }

    deinit { timer?.invalidate() }
}
