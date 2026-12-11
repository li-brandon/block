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
        MenuBarExtra {
            MenuView(store: store)
        } label: {
            Image(nsImage: Self.statusLight(on: store.isOn))
                .accessibilityLabel(store.isOn ? "Block, on" : "Block, off")
        }
        .menuBarExtraStyle(.window)
    }

    // Not a template image, so the menu bar keeps its color; drawn on demand so it's sharp at every display scale.
    // On is a solid dot and off is a ring, so the state reads without relying on red vs green.
    private static func statusLight(on: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            let disc = rect.insetBy(dx: 1, dy: 1)
            guard on else {
                let ring = NSBezierPath(ovalIn: disc.insetBy(dx: 1, dy: 1))
                ring.lineWidth = 2
                NSColor.systemRed.setStroke()
                ring.stroke()
                return true
            }
            let base = NSColor.systemGreen
            let circle = NSBezierPath(ovalIn: disc)
            NSGradient(
                starting: base.blended(withFraction: 0.3, of: .white) ?? base,
                ending: base.blended(withFraction: 0.15, of: .black) ?? base
            )?.draw(in: circle, angle: -90)
            (base.blended(withFraction: 0.5, of: .black) ?? base).withAlphaComponent(0.55).setStroke()
            circle.lineWidth = 0.75
            circle.stroke()
            NSColor.white.withAlphaComponent(0.4).setFill()
            NSBezierPath(ovalIn: NSRect(x: disc.midX - 3.5, y: disc.maxY - 5, width: 7, height: 3.5)).fill()
            return true
        }
        image.isTemplate = false
        return image
    }
}
