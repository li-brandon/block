import Testing

struct MatcherTests {
    @Test(arguments: [
        ("youtube.com", "youtube.com"),
        ("  YouTube.COM  ", "youtube.com"),
        ("www.youtube.com", "youtube.com"),
        ("https://www.youtube.com/watch?v=1", "youtube.com"),
        ("http://user:pass@news.ycombinator.com:8080/item#top", "news.ycombinator.com"),
        ("example.com.", "example.com"),
    ])
    func normalizes(input: String, expected: String) {
        #expect(Matcher.normalize(input) == expected)
    }

    @Test(arguments: ["", "   ", "localhost", "not a site.com", "https://", "."])
    func rejects(input: String) {
        #expect(Matcher.normalize(input) == nil)
    }

    @Test(arguments: [
        "https://youtube.com",
        "https://m.youtube.com/watch?v=1",
        "https://WWW.YOUTUBE.COM/",
        "http://youtube.com:8080/path",
        "https://youtube.com./",
    ])
    func blocks(url: String) {
        #expect(Matcher.isBlocked(url: url, sites: ["youtube.com"]))
    }

    @Test(arguments: [
        "https://notyoutube.com",
        "https://youtube.com.evil.net",
        "about:blank",
        "file:///Applications/Block.app/Contents/Resources/blocked.html?site=youtube.com",
        "",
    ])
    func allows(url: String) {
        #expect(!Matcher.isBlocked(url: url, sites: ["youtube.com"]))
    }

    @Test(arguments: ["https://bücher.de/", "https://xn--bcher-kva.de/", "https://b%C3%BCcher.de/x", "https://shop.BÜCHER.de"])
    func blocksInternationalDomains(url: String) {
        #expect(Matcher.isBlocked(url: url, sites: [Matcher.normalize("Bücher.de")!]))
        #expect(Matcher.isBlocked(url: url, sites: ["xn--bcher-kva.de"]))
    }

    @Test func emptyListBlocksNothing() {
        #expect(!Matcher.isBlocked(url: "https://youtube.com", sites: []))
    }
}
