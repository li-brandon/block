import SwiftUI

struct MenuView: View {
    @Bindable var store: Store
    @State private var draft = ""
    private let browsers = Browser.installed

    private var siteRows: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(store.sites, id: \.self) { site in
                SiteRow(site: site) { store.remove(site) }
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Block")
                    .font(.title3.weight(.semibold))
                Spacer()
                Toggle("Blocking", isOn: $store.isOn)
                    .toggleStyle(.switch)
                    .labelsHidden()
            }

            VStack(alignment: .leading, spacing: 6) {
                SectionLabel("Sites")
                TextField("Add a site…", text: $draft)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        if store.add(draft) { draft = "" }
                    }
                // shortcut: a fixed 6-row cap; switch to a measured height if row sizes start to vary.
                if store.sites.count > 6 {
                    ScrollView { siteRows }.frame(height: 180)
                } else {
                    siteRows
                }
            }
            .animation(.snappy, value: store.sites)

            if !browsers.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel("Browsers")
                    HStack(spacing: 12) {
                        ForEach(browsers) { browser in
                            BrowserToggle(
                                browser: browser,
                                isOn: store.browsers.contains(browser.bundleID),
                                isDenied: store.access[browser.bundleID] == .denied
                            ) {
                                if store.browsers.contains(browser.bundleID) {
                                    store.browsers.remove(browser.bundleID)
                                } else {
                                    store.browsers.insert(browser.bundleID)
                                }
                            }
                        }
                    }
                }
            }

            HStack {
                Spacer()
                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .buttonStyle(.borderless)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .keyboardShortcut("q")
            }
        }
        .padding(16)
        .frame(width: 300)
    }
}

private struct SectionLabel: View {
    let title: String
    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
    }
}

private struct SiteRow: View {
    let site: String
    let remove: () -> Void
    @State private var isHovering = false

    var body: some View {
        HStack {
            Text(site)
                .font(.callout)
                .lineLimit(1)
                .truncationMode(.middle)
            Spacer()
            Button(action: remove) {
                Image(systemName: "xmark.circle.fill")
            }
            .buttonStyle(.plain)
            .foregroundStyle(.tertiary)
            .opacity(isHovering ? 1 : 0)
            .accessibilityLabel("Remove \(site)")
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
    }
}

private struct BrowserToggle: View {
    let browser: Browser
    let isOn: Bool
    let isDenied: Bool
    let toggle: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button(action: toggle) {
            Group {
                if let icon = browser.icon {
                    Image(nsImage: icon).resizable()
                } else {
                    Image(systemName: "globe").resizable()
                }
            }
            .frame(width: 28, height: 28)
            .grayscale(isOn ? 0 : 1)
            .opacity(isOn ? 1 : 0.35)
            .animation(.snappy, value: isOn)
        }
        .buttonStyle(.plain)
        .help(browser.name)
        .accessibilityLabel(browser.name)
        .accessibilityValue(isOn ? "On" : "Off")
        .overlay(alignment: .topTrailing) {
            if isDenied {
                Button {
                    openURL(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation")!)
                } label: {
                    Circle()
                        .fill(.orange)
                        .frame(width: 7, height: 7)
                        .padding(4)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .offset(x: 6, y: -6)
                .help("\(browser.name) needs Automation permission")
                .accessibilityLabel("Allow Block to control \(browser.name)")
            }
        }
    }
}
