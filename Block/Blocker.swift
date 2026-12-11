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

    private func tick() {
        guard !store.sites.isEmpty, let blockedPage else { return }
        for browser in Browser.all where store.browsers.contains(browser.bundleID) && browser.isRunning {
            let id = browser.bundleID
            // Window ids and tab URLs come back from one Apple Event, so they line up even if the user reorders windows.
            guard let result = run(browser.family.readScript(id), for: id),
                  let windowIDs = result.atIndex(1), let urls = result.atIndex(2),
                  windowIDs.numberOfItems == urls.numberOfItems
            else { continue }
            for w in stride(from: 1, through: urls.numberOfItems, by: 1) {
                guard let tabs = urls.atIndex(w) else { continue }
                let windowID = Int(windowIDs.atIndex(w)?.int32Value ?? 0)
                for t in stride(from: 1, through: tabs.numberOfItems, by: 1) {
                    guard let url = tabs.atIndex(t)?.stringValue,
                          let site = store.sites.first(where: { Matcher.isBlocked(url: url, sites: [$0]) }),
                          var page = URLComponents(url: blockedPage, resolvingAgainstBaseURL: false)
                    else { continue }
                    page.queryItems = [URLQueryItem(name: "site", value: site)]
                    guard let target = page.url?.absoluteString else { continue }
                    run(browser.family.setScript(id, window: windowID, tab: t, url: target), for: id)
                }
            }
        }
    }

    @discardableResult
    private func run(_ source: String, for id: String) -> NSAppleEventDescriptor? {
        var error: NSDictionary?
        let result = NSAppleScript(source: source)?.executeAndReturnError(&error)
        if let code = error?[NSAppleScript.errorNumber] as? Int {
            if code == -1743 { set(.denied, for: id) }
            return nil
        }
        set(.granted, for: id)
        return result
    }

    // Writing the same value each second would still invalidate the popover.
    private func set(_ access: Access, for id: String) {
        if store.access[id] != access { store.access[id] = access }
    }
}
