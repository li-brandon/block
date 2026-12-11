import SwiftUI

@main
struct BlockApp: App {
    var body: some Scene {
        MenuBarExtra("Block", systemImage: "shield") {
            Text("Block")
        }
        .menuBarExtraStyle(.window)
    }
}
