import AppKit
import Carbon.HIToolbox

/// A keyboard shortcut that works while any app is in front. Carbon's hot keys need no Accessibility
/// permission, unlike watching every key press.
@MainActor
final class GlobalHotKey {
    /// ⌃⌥M: mute or unmute the microphone. Free in macOS and in common apps.
    static let microphone = (keyCode: UInt32(kVK_ANSI_M), modifiers: UInt32(controlKey | optionKey), title: "⌃⌥M",
                             menuKey: "m", menuModifiers: NSEvent.ModifierFlags([.control, .option]))

    private var hotKey: EventHotKeyRef?
    private var handler: EventHandlerRef?
    private let action: () -> Void

    /// Nil when another app already took the shortcut.
    init?(keyCode: UInt32, modifiers: UInt32, action: @escaping () -> Void) {
        self.action = action
        var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let installed = InstallEventHandler(GetApplicationEventTarget(), { _, _, context in
            guard let context else { return noErr }
            let hotKey = Unmanaged<GlobalHotKey>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { hotKey.action() }
            return noErr
        }, 1, &pressed, Unmanaged.passUnretained(self).toOpaque(), &handler)
        let id = EventHotKeyID(signature: OSType(0x4D584252), id: 1) // "MXBR"
        let registered = RegisterEventHotKey(keyCode, modifiers, id, GetApplicationEventTarget(), 0, &hotKey)
        guard installed == noErr, registered == noErr else {
            if let handler { RemoveEventHandler(handler) }
            return nil
        }
    }

    isolated deinit {
        if let hotKey { UnregisterEventHotKey(hotKey) }
        if let handler { RemoveEventHandler(handler) }
    }
}
