import Sparkle

/// Replaces the whole app, daemon included, with new releases. The daemon
/// restarts by itself when its executable changes.
@MainActor
final class Updater: NSObject, ObservableObject, SPUUpdaterDelegate {
    static let shared = Updater()
    private lazy var controller = SPUStandardUpdaterController(
        startingUpdater: true, updaterDelegate: self, userDriverDelegate: nil)

    func start() { _ = controller }

    var automatic: Bool {
        get { controller.updater.automaticallyDownloadsUpdates }
        set {
            objectWillChange.send()
            controller.updater.automaticallyDownloadsUpdates = newValue
        }
    }

    func check() { controller.checkForUpdates(nil) }

    // A menu bar app rarely quits, so don't wait for that to install.
    nonisolated func updater(_ updater: SPUUpdater, willInstallUpdateOnQuit item: SUAppcastItem,
                             immediateInstallationBlock install: @escaping () -> Void) -> Bool {
        install()
        return true
    }
}
