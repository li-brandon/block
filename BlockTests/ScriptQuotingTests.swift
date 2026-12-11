import Foundation
import Testing

struct ScriptQuotingTests {
    // URLs come from web pages, so quoting is the boundary that keeps them from running as AppleScript.
    @Test(arguments: [
        #"plain"#,
        #"say "hi""#,
        #"back\slash"#,
        #"\""#,
        "line\nbreak",
        #"" & (do shell script "echo pwned") & ""#,
        "https://example.com/?q=\"x\"&y=\\z",
    ])
    func roundTrips(text: String) throws {
        var error: NSDictionary?
        let result = NSAppleScript(source: "return " + Browser.Family.quoted(text))?.executeAndReturnError(&error)
        #expect(error == nil)
        #expect(result?.stringValue == text)
    }
}
