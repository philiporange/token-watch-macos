import AppKit

/// Runs the menu bar app on the AppKit lifecycle. A SwiftUI `App` must declare
/// a scene, and macOS can open that scene's window at launch.
@main
@MainActor
enum TokenWatchApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        // NSApplication holds its delegate weakly.
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = UsageStore()
    private lazy var usageAPIServer = UsageAPIServer(store: store)
    private lazy var optionsWindowController = OptionsWindowController(store: store, apiServer: usageAPIServer)
    private lazy var historyWindowController = UsageHistoryWindowController(store: store)
    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.mainMenu = makeMainMenu()
        _ = usageAPIServer

        statusItemController = StatusItemController(
            store: store,
            openSettings: { [weak self] in self?.showOptions() },
            openHistory: { [weak self] in self?.historyWindowController.show() }
        )
        store.bankedResetReminders.onReminderClicked = { [weak self] in
            self?.statusItemController?.showPopover()
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    @objc private func showOptions() {
        optionsWindowController.show()
    }

    /// An accessory app never displays its menu bar, but the menu still
    /// supplies the keyboard shortcuts for its windows and text fields.
    private func makeMainMenu() -> NSMenu {
        let options = NSMenuItem(title: "Options...", action: #selector(showOptions), keyEquivalent: ",")
        options.target = self
        let redo = NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]

        let menus: [(title: String, items: [NSMenuItem])] = [
            ("Token Watch", [
                options,
                NSMenuItem(title: "Quit Token Watch", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"),
            ]),
            ("Edit", [
                NSMenuItem(title: "Undo", action: Selector(("undo:")), keyEquivalent: "z"),
                redo,
                NSMenuItem(title: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x"),
                NSMenuItem(title: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c"),
                NSMenuItem(title: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v"),
                NSMenuItem(title: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a"),
            ]),
            ("Window", [
                NSMenuItem(title: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m"),
                NSMenuItem(title: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w"),
            ]),
        ]

        let mainMenu = NSMenu()
        for menu in menus {
            let submenu = NSMenu(title: menu.title)
            submenu.items = menu.items
            let item = NSMenuItem(title: menu.title, action: nil, keyEquivalent: "")
            item.submenu = submenu
            mainMenu.addItem(item)
        }
        return mainMenu
    }
}
