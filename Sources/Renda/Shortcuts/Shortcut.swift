import AppKit
import Carbon.HIToolbox

struct Shortcut: Codable, Hashable {
  let code: UInt16
  let flags: CGEventFlags.RawValue
  let key: String

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.code == rhs.code && lhs.flags == rhs.flags
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(code)
    hasher.combine(flags)
  }

  private static let modifiers: [(CGEventFlags, Int, String)] = [
    (.maskControl, controlKey, "⌃"), (.maskAlternate, optionKey, "⌥"),
    (.maskShift, shiftKey, "⇧"), (.maskCommand, cmdKey, "⌘"),
  ]

  private var active: [(CGEventFlags, Int, String)] {
    Self.modifiers.filter { CGEventFlags(rawValue: flags).contains($0.0) }
  }

  var carbonFlags: UInt32 { active.reduce(0) { $0 | UInt32($1.1) } }
  var label: String { active.map(\.2).joined() + key }

  init(code: UInt16, flags: CGEventFlags = [], key: String) {
    self.code = code
    self.flags = flags.rawValue
    self.key = key
  }

  init(event: NSEvent) {
    let names = [
      36: "↩", 48: "⇥", 49: "Space", 51: "⌫", 53: "Esc", 76: "Enter", 117: "⌦",
      123: "←", 124: "→", 125: "↓", 126: "↑", 115: "Home", 119: "End", 116: "PgUp", 121: "PgDn",
    ]
    let raw = event.characters(byApplyingModifiers: []) ?? ""
    let name: String
    if let special = names[Int(event.keyCode)] {
      name = special
    } else if let value = raw.unicodeScalars.first?.value, (0xf704...0xf726).contains(value) {
      name = "F\(value - 0xf703)"
    } else {
      name = raw.isEmpty ? "Key \(event.keyCode)" : raw.uppercased()
    }
    let mask: NSEvent.ModifierFlags = [.control, .option, .shift, .command]
    self.init(
      code: event.keyCode,
      flags: CGEventFlags(rawValue: UInt64(event.modifierFlags.intersection(mask).rawValue)),
      key: name)
  }
}
