import AppKit
import Carbon.HIToolbox

/// A key combination. `key` is what to show for the key itself.
struct Shortcut: Codable, Equatable {
    var code: UInt32
    var modifiers: UInt32
    var key: String

    var label: String {
        [(controlKey, "⌃"), (optionKey, "⌥"), (shiftKey, "⇧"), (cmdKey, "⌘")]
            .filter { modifiers & UInt32($0.0) != 0 }.map(\.1).joined() + key
    }

    init(_ code: Int, _ modifiers: Int, _ key: String) {
        self.code = UInt32(code); self.modifiers = UInt32(modifiers); self.key = key
    }

    /// Nil unless Command, Option or Control is held, so plain typing is never taken over.
    init?(event: NSEvent) {
        let flags = event.modifierFlags
        guard !flags.isDisjoint(with: [.command, .option, .control]) else { return nil }
        let carbon = (flags.contains(.command) ? cmdKey : 0) | (flags.contains(.option) ? optionKey : 0)
            | (flags.contains(.control) ? controlKey : 0) | (flags.contains(.shift) ? shiftKey : 0)
        let special = [kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
                       kVK_Return: "↩", kVK_Delete: "⌫", kVK_Space: "Space", kVK_Tab: "⇥"]
        let code = Int(event.keyCode)
        self.init(code, carbon, special[code] ?? (event.charactersIgnoringModifiers ?? "?").uppercased())
    }
}

/// System-wide shortcuts. Registering them needs no permission.
enum HotKeys {
    private static var actions: [UInt32: () -> Void] = [:]
    private static var refs: [EventHotKeyRef] = []
    private static var installed = false

    static func removeAll() {
        refs.forEach { UnregisterEventHotKey($0) }
        refs = []
        actions = [:]
    }

    @discardableResult
    static func add(_ shortcut: Shortcut, _ action: @escaping () -> Void) -> Bool {
        installHandler()
        let id = UInt32(actions.count + 1)
        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(shortcut.code, shortcut.modifiers, EventHotKeyID(signature: 0x4D415050, id: id),
                                         GetApplicationEventTarget(), 0, &ref)
        guard status == noErr, let ref else { return false }
        refs.append(ref)
        actions[id] = action
        return true
    }

    private static func installHandler() {
        guard !installed else { return }
        installed = true
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var id = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            HotKeys.actions[id.id]?()
            return noErr
        }, 1, &type, nil, nil)
    }
}
