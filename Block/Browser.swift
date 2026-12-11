import AppKit

struct Browser: Identifiable {
    nonisolated enum Family {
        case safari, chromium

        // Safari and Chromium share AppleScript tab syntax today; a browser that differs (Arc, maybe) gets its own case here.
        func readScript(_ id: String) -> String {
            "with timeout of 2 seconds\ntell application id \"\(id)\" to get {id of every window, URL of every tab of every window}\nend timeout"
        }

        func setScript(_ id: String, window: Int, tab: Int, url: String) -> String {
            let escaped = url.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
            return "with timeout of 2 seconds\ntell application id \"\(id)\" to set URL of tab \(tab) of window id \(window) to \"\(escaped)\"\nend timeout"
        }
    }

    let name: String
    let bundleID: String
    let family: Family

    var id: String { bundleID }

    static let all: [Browser] = [
        Browser(name: "Safari", bundleID: "com.apple.Safari", family: .safari),
        Browser(name: "Chrome", bundleID: "com.google.Chrome", family: .chromium),
        Browser(name: "Brave", bundleID: "com.brave.Browser", family: .chromium),
        Browser(name: "Edge", bundleID: "com.microsoft.edgemac", family: .chromium),
        Browser(name: "Vivaldi", bundleID: "com.vivaldi.Vivaldi", family: .chromium),
        Browser(name: "Opera", bundleID: "com.operasoftware.Opera", family: .chromium),
        Browser(name: "Arc", bundleID: "company.thebrowser.Browser", family: .chromium),
    ]

    static var installed: [Browser] {
        all.filter { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0.bundleID) != nil }
    }

    var icon: NSImage? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID).map { NSWorkspace.shared.icon(forFile: $0.path) }
    }

    var isRunning: Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).isEmpty
    }
}

enum Access {
    case unknown, granted, denied
}
