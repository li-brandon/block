import Foundation
import Observation

@Observable
final class Store {
    var sites: [String] { didSet { UserDefaults.standard.set(sites, forKey: "sites") } }
    var browsers: Set<String> { didSet { UserDefaults.standard.set(Array(browsers), forKey: "browsers") } }
    var isOn: Bool { didSet { UserDefaults.standard.set(isOn, forKey: "isOn") } }
    var access: [String: Access] = [:]

    init() {
        let defaults = UserDefaults.standard
        sites = defaults.stringArray(forKey: "sites") ?? []
        browsers = Set(defaults.stringArray(forKey: "browsers") ?? Browser.installed.map(\.bundleID))
        isOn = defaults.bool(forKey: "isOn")
    }

    func add(_ input: String) {
        guard let site = Matcher.normalize(input), !sites.contains(site) else { return }
        sites.append(site)
    }

    func remove(_ site: String) {
        sites.removeAll { $0 == site }
    }
}
