import Foundation

nonisolated enum Matcher {
    /// Turns what the user typed ("https://www.YouTube.com/watch?v=1") into a bare domain ("youtube.com").
    static func normalize(_ input: String) -> String? {
        var s = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let scheme = s.range(of: "://") { s = String(s[scheme.upperBound...]) }
        if let end = s.firstIndex(where: { "/?#".contains($0) }) { s = String(s[..<end]) }
        if let at = s.lastIndex(of: "@") { s = String(s[s.index(after: at)...]) }
        if let colon = s.firstIndex(of: ":") { s = String(s[..<colon]) }
        if s.hasPrefix("www.") { s.removeFirst(4) }
        while s.hasSuffix(".") { s.removeLast() }
        guard s.contains("."), !s.contains(" "), !s.hasPrefix(".") else { return nil }
        return s
    }

    static func isBlocked(url: String, sites: [String]) -> Bool {
        guard var host = URL(string: url)?.host(percentEncoded: false).flatMap(ascii) else { return false }
        while host.hasSuffix(".") { host.removeLast() }
        return sites.compactMap(ascii).contains { host == $0 || host.hasSuffix("." + $0) }
    }

    // Browsers report international hosts as Punycode or percent-encoded, so both sides compare in ASCII form.
    private static func ascii(_ host: String) -> String? {
        var c = URLComponents()
        c.host = host
        return c.encodedHost?.lowercased()
    }
}
