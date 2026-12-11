import SwiftUI

@main
struct BlockApp: App {
    @State private var store: Store
    private let blocker: Blocker

    init() {
        let store = Store()
        _store = State(initialValue: store)
        blocker = Blocker(store: store)
    }

    var body: some Scene {
        MenuBarExtra("Block", systemImage: store.isOn ? "shield.fill" : "shield") {
            MenuView(store: store)
        }
        .menuBarExtraStyle(.window)
    }
}
