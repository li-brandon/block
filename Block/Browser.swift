import AppKit

struct Browser: Identifiable {
    nonisolated enum Family {
        case safari, chromium

        // Safari and Chromium share AppleScript tab syntax today; a browser that differs (Arc, maybe) gets its own case here.
        func readScript(_ id: String) -> String {
            guarded(id, "get {id of every window, URL of every tab of every window}")
        }

        // Only redirects if the tab still shows the sampled URL, so a tab closed or reordered since the read is left alone.
        func setScript(_ id: String, window: Int, tab: Int, from current: String, to url: String) -> String {
            guarded(id, "tell tab \(tab) of window id \(window) to if URL is \(Self.quoted(current)) then set URL to \(Self.quoted(url))")
        }

        // `tell` launches an app that isn't running, so check first: the user may have quit the browser since the tick began.
        private func guarded(_ id: String, _ command: String) -> String {
            "if application id \"\(id)\" is running then\nwith timeout of 2 seconds\ntell application id \"\(id)\" to \(command)\nend timeout\nend if"
        }

        static func quoted(_ s: String) -> String {
            "\"" + s.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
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

nonisolated enum Access {
    case unknown, granted, denied
}
