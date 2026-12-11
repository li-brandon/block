import AppKit
import Observation

final class Blocker {
    private let store: Store
    private var timer: Timer?
    private let blockedPage = Bundle.main.url(forResource: "blocked", withExtension: "html")

    init(store: Store) {
        self.store = store
        follow()
    }

    // Lives outside the popover so a saved isOn starts blocking at launch, before the menu is ever opened.
    private func follow() {
        let isOn = withObservationTracking { store.isOn } onChange: { [weak self] in
            // onChange fires before the new value is stored, so re-read on the next main-actor turn.
            Task { @MainActor in self?.follow() }
        }
        timer?.invalidate()
        timer = nil
        guard isOn else { return }
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private var inFlight: Set<String> = []
    private let queues = Dictionary(uniqueKeysWithValues: Browser.all.map { ($0.bundleID, DispatchQueue(label: "Block.\($0.bundleID)")) })

    // Each browser gets its own queue and at most one request in flight, so a hung browser can't freeze the menu or stall the others.
    private func tick() {
        guard !store.sites.isEmpty, let blockedPage else { return }
        let sites = store.sites
        for browser in Browser.all where store.browsers.contains(browser.bundleID) && browser.isRunning && !inFlight.contains(browser.bundleID) {
            let id = browser.bundleID, family = browser.family
            inFlight.insert(id)
            queues[id]?.async { [weak self] in
                let access = Self.sweep(id, family: family, sites: sites, blockedPage: blockedPage)
                Task { @MainActor in
                    self?.inFlight.remove(id)
                    if let access { self?.set(access, for: id) }
                }
            }
        }
    }

    // Returns nil when the error says nothing about permission (e.g. the browser timed out or quit mid-request).
    private nonisolated static func sweep(_ id: String, family: Browser.Family, sites: [String], blockedPage: URL) -> Access? {
        // Window ids and tab URLs come back from one Apple Event, so they line up even if the user reorders windows.
        let (result, access) = run(family.readScript(id))
        guard let result, let windowIDs = result.atIndex(1), let urls = result.atIndex(2),
              windowIDs.numberOfItems == urls.numberOfItems
        else { return access }
        for w in stride(from: 1, through: urls.numberOfItems, by: 1) {
            guard let tabs = urls.atIndex(w) else { continue }
            let windowID = Int(windowIDs.atIndex(w)?.int32Value ?? 0)
            for t in stride(from: 1, through: tabs.numberOfItems, by: 1) {
                guard let url = tabs.atIndex(t)?.stringValue,
                      let site = sites.first(where: { Matcher.isBlocked(url: url, sites: [$0]) }),
                      var page = URLComponents(url: blockedPage, resolvingAgainstBaseURL: false)
                else { continue }
                page.queryItems = [URLQueryItem(name: "site", value: site)]
                guard let target = page.url?.absoluteString else { continue }
                // Stop at the first failure so a hung browser can't keep redirecting after blocking is turned off.
                guard run(family.setScript(id, window: windowID, tab: t, from: url, to: target)).1 == .granted else { return access }
            }
        }
        return access
    }

    private nonisolated static func run(_ source: String) -> (NSAppleEventDescriptor?, Access?) {
        var error: NSDictionary?
        let result = NSAppleScript(source: source)?.executeAndReturnError(&error)
        guard let code = error?[NSAppleScript.errorNumber] as? Int else { return (result, .granted) }
        return (nil, code == -1743 ? .denied : nil)
    }

    // Writing the same value each second would still invalidate the popover.
    private func set(_ access: Access, for id: String) {
        if store.access[id] != access { store.access[id] = access }
    }
}
