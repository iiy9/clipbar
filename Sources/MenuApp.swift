import AppKit
import ServiceManagement
import SwiftUI

/// A menu bar icon that opens a panel. Portbar, Clipbar and Cambar share this file.
final class MenuApp: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let item: NSStatusItem
    private let popover = NSPopover()
    private let symbol: String
    private let onOpen: () -> Void
    private let onClose: () -> Void

    init(symbol: String, onOpen: @escaping () -> Void = {}, onClose: @escaping () -> Void = {}, panel: some View) {
        self.symbol = symbol
        self.onOpen = onOpen
        self.onClose = onClose
        // Start at the left end of the icons, where coming and going does not push others around.
        let key = "NSStatusItem Preferred Position main"
        if UserDefaults.standard.object(forKey: key) == nil { UserDefaults.standard.set(5000, forKey: key) }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = "main"
        super.init()
        let controller = NSHostingController(rootView: panel)
        controller.sizingOptions = .preferredContentSize
        popover.contentViewController = controller
        popover.behavior = .transient
        popover.delegate = self
    }

    func run() {
        let app = NSApplication.shared
        app.delegate = self
        app.setActivationPolicy(.accessory)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: appName)
        item.button?.target = self
        item.button?.action = #selector(toggle)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        if !popover.isShown { toggle() }
        return false
    }

    @objc func toggle() {
        guard let button = item.button, !popover.isShown else { return popover.performClose(nil) }
        onOpen()
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    func close() { popover.performClose(nil) }

    func popoverDidClose(_ notification: Notification) { onClose() }
}

let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? ProcessInfo.processInfo.processName

struct PanelHeader<Trailing: View>: View {
    let subtitle: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(appName).font(.headline)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            trailing
        }
        .padding(14)
    }
}

struct PanelFooter: View {
    @State private var startsAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        HStack {
            Toggle("Start at login", isOn: Binding(get: { startsAtLogin }, set: { on in
                if on { try? SMAppService.mainApp.register() } else { try? SMAppService.mainApp.unregister() }
                startsAtLogin = SMAppService.mainApp.status == .enabled
            }))
            .toggleStyle(.switch).controlSize(.mini)
            Spacer()
            Button("Quit") { NSApp.terminate(nil) }
        }
        .padding(14)
    }
}

/// Explains a missing permission and opens the right page in System Settings.
struct PermissionNote: View {
    let text: String
    let button: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(.callout).fixedSize(horizontal: false, vertical: true)
            Button(button, action: action)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
    }
}

func openPrivacySettings(_ page: String) {
    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?\(page)")!)
}
