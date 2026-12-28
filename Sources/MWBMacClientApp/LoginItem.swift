import Combine
import ServiceManagement

/// The system owns the preference. Never re-register on ordinary launches,
/// even when the user previously enabled it in the app.
final class LoginItem: ObservableObject {
    typealias Status = SMAppService.Status
    @Published private(set) var status: Status
    @Published private(set) var changeFailed = false

    private let read: () -> Status
    private let apply: (Bool) throws -> Void

    init(read: @escaping () -> Status = { SMAppService.mainApp.status },
         apply: @escaping (Bool) throws -> Void = { enabled in
             if enabled { try SMAppService.mainApp.register() }
             else { try SMAppService.mainApp.unregister() }
         }) {
        self.read = read
        self.apply = apply
        status = read()
    }

    var enabled: Bool { status == .enabled }
    var needsApproval: Bool { status == .requiresApproval }

    func refresh() {
        let current = read()
        if current != status {
            status = current
            changeFailed = false
        }
    }

    func setEnabled(_ requested: Bool) {
        refresh()
        changeFailed = false
        guard requested != enabled, !needsApproval else { return }
        do {
            try apply(requested)
        } catch {
            // Another change in System Settings may have won the race.
            // The status below also covers unsuccessful registration.
        }
        refresh()
        changeFailed = !needsApproval && enabled != requested
    }

    func openSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }

    var diagnostic: String {
        switch status {
        case .enabled: return "enabled"
        case .requiresApproval: return "requiresApproval"
        case .notRegistered: return "notRegistered"
        case .notFound: return "notFound"
        @unknown default: return "unknown"
        }
    }
}
