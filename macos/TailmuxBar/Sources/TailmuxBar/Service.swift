import Foundation

/// Installs the daemon inside this app as a root LaunchDaemon.
@MainActor
final class Service: ObservableObject {
    static let shared = Service()
    @Published var starting = false
    @Published var error: String?

    /// `sudo brew services` left its daemon behind; install replaces it.
    var homebrewInstalled: Bool {
        ["sh.brew.tailmux", "homebrew.mxcl.tailmux"].contains {
            FileManager.default.fileExists(atPath: "/Library/LaunchDaemons/\($0).plist")
        }
    }

    func install() {
        guard let tailmux = Bundle.main.url(forAuxiliaryExecutable: "tailmux")?.path else { return }
        starting = true
        error = nil
        let p = Process()
        let stderr = Pipe()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        p.arguments = [
            "-e", "on run argv",
            "-e", "do shell script quoted form of item 1 of argv & \" service install\" with administrator privileges",
            "-e", "end run",
            tailmux,
        ]
        p.standardError = stderr
        p.terminationHandler = { p in
            let message = String(decoding: stderr.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
            Task { @MainActor in
                self.starting = false
                if p.terminationStatus != 0 { self.error = message }
            }
        }
        do { try p.run() } catch {
            starting = false
            self.error = error.localizedDescription
        }
    }
}
