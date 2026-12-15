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
            Image(nsImage: Self.shutter(on: store.isOn))
                .accessibilityLabel(store.isOn ? "Block, on" : "Block, off")
        }
        .menuBarExtraStyle(.window)
    }

    // Not a template image, so the menu bar keeps its color; drawn on demand so it's sharp at every display scale.
    // A closed iris (on) vs an open one (off) reads the state without relying on red vs green.
    private static func shutter(on: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            let base: NSColor = on ? .systemGreen : .systemRed
            let center = NSPoint(x: rect.midX, y: rect.midY)
            let radius: CGFloat = 8
            let opening: CGFloat = on ? 1.6 : 4.2
            let blades = 6
            let corners = (0..<blades).map { i -> NSPoint in
                let angle = CGFloat(i) * 2 * .pi / CGFloat(blades) + .pi / 2
                return NSPoint(x: center.x + opening * cos(angle), y: center.y + opening * sin(angle))
            }
            let disc = NSRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)

            let body = NSBezierPath(ovalIn: disc)
            let hole = NSBezierPath()
            hole.move(to: corners[0])
            corners.dropFirst().forEach { hole.line(to: $0) }
            hole.close()
            body.append(hole)
            body.windingRule = .evenOdd
            NSGradient(
                starting: base.blended(withFraction: 0.3, of: .white) ?? base,
                ending: base.blended(withFraction: 0.15, of: .black) ?? base
            )?.draw(in: body, angle: -90)

            // Blade seams: each edge of the opening runs on past its corner to the rim.
            NSGraphicsContext.saveGraphicsState()
            NSBezierPath(ovalIn: disc).addClip()
            let seams = NSBezierPath()
            for i in 0..<blades {
                let a = corners[i], b = corners[(i + 1) % blades]
                let length = hypot(b.x - a.x, b.y - a.y)
                seams.move(to: a)
                seams.line(to: NSPoint(x: a.x + (b.x - a.x) / length * 2 * radius, y: a.y + (b.y - a.y) / length * 2 * radius))
            }
            seams.lineWidth = 0.9
            (base.blended(withFraction: 0.55, of: .black) ?? base).setStroke()
            seams.stroke()
            NSGraphicsContext.restoreGraphicsState()
            return true
        }
        image.isTemplate = false
        return image
    }
}
