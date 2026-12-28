import ServiceManagement

@main struct LoginItemTests {
    static func main() {
        var status = SMAppService.Status.notRegistered
        var changes = [Bool]()
        let item = LoginItem(read: { status }, apply: {
            changes.append($0)
            status = $0 ? .enabled : .notRegistered
        })
        precondition(!item.enabled && changes.isEmpty)
        item.setEnabled(true)
        item.setEnabled(true)
        precondition(item.enabled && changes == [true])
        item.setEnabled(false)
        precondition(!item.enabled && changes == [true, false])
        status = .requiresApproval
        item.refresh()
        item.setEnabled(true)
        precondition(item.needsApproval && !item.enabled && changes.count == 2)
        status = .enabled
        item.refresh()
        precondition(item.enabled && !item.needsApproval)
        status = .notRegistered
        item.refresh()
        precondition(!item.enabled && changes.count == 2)

        enum Failure: Error { case rejected }
        let rejected = LoginItem(read: { status }, apply: { _ in throw Failure.rejected })
        rejected.setEnabled(true)
        precondition(!rejected.enabled && rejected.changeFailed)
        status = .enabled
        rejected.refresh()
        precondition(rejected.enabled && !rejected.changeFailed)
        rejected.setEnabled(false)
        precondition(rejected.enabled && rejected.changeFailed)
        let pending = LoginItem(read: { status }, apply: { _ in status = .requiresApproval })
        pending.setEnabled(false)
        precondition(!pending.enabled && pending.needsApproval && !pending.changeFailed)
        print("PASS login item on/off, duplicate requests, external changes, approval and errors")
    }
}
