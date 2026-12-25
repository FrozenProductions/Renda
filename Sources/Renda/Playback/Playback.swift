import AppKit

enum Playback {
  enum Failure: LocalizedError {
    case unavailable, heldModifiers, access

    var errorDescription: String? {
      switch self {
      case .unavailable: "macOS couldn’t create an input event."
      case .heldModifiers: "Release modifier keys before running."
      case .access: "Enable Renda in System Settings → Privacy & Security → Accessibility."
      }
    }
  }

  static func waitForRelease() async throws {
    let modifiers: CGEventFlags = [.maskCommand, .maskAlternate, .maskControl, .maskShift]
    let deadline = ContinuousClock.now + .seconds(2)
    while !CGEventSource.flagsState(.combinedSessionState).intersection(modifiers).isEmpty {
      guard ContinuousClock.now < deadline else { throw Failure.heldModifiers }
      try await Task.sleep(for: .milliseconds(20))
    }
  }

  static func click(
    _ button: Autoclicker.MouseButton,
    post: (CGEvent) -> Void = { $0.post(tap: .cghidEventTap) }
  ) throws {
    guard let point = CGEvent(source: nil)?.location else { throw Failure.unavailable }
    let events: (CGMouseButton, CGEventType, CGEventType) =
      switch button {
      case .left: (.left, .leftMouseDown, .leftMouseUp)
      case .right: (.right, .rightMouseDown, .rightMouseUp)
      case .middle: (.center, .otherMouseDown, .otherMouseUp)
      }
    guard
      let down = CGEvent(
        mouseEventSource: nil, mouseType: events.1, mouseCursorPosition: point,
        mouseButton: events.0),
      let up = CGEvent(
        mouseEventSource: nil, mouseType: events.2, mouseCursorPosition: point,
        mouseButton: events.0)
    else { throw Failure.unavailable }
    for event in [down, up] {
      event.flags = []
      event.setIntegerValueField(.mouseEventClickState, value: 1)
      post(event)
    }
  }
}
