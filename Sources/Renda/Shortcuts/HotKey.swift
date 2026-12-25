import Carbon.HIToolbox
import Foundation

@MainActor
final class HotKey {
  private static let signature: OSType = 0x524E_4441  // RNDA
  private var handler: EventHandlerRef?
  private var registration: EventHotKeyRef?
  private var current: Shortcut?
  private var nextID: UInt32 = 0
  var onRelease: (() -> Void)?

  func install() {
    guard handler == nil else { return }
    var release = EventTypeSpec(
      eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyReleased))
    let context = Unmanaged.passRetained(self)
    let status = InstallEventHandler(
      GetApplicationEventTarget(),
      { _, event, context in
        guard let context else { return OSStatus(eventNotHandledErr) }
        var key = EventHotKeyID()
        guard
          GetEventParameter(
            event, EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &key)
            == noErr,
          key.signature == HotKey.signature
        else { return OSStatus(eventNotHandledErr) }
        let owner = Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue()
        let number = key.id
        DispatchQueue.main.async {
          if owner.registration != nil && number == owner.nextID { owner.onRelease?() }
        }
        return noErr
      }, 1, &release, context.toOpaque(), &handler)
    if status != noErr {
      context.release()
      NSLog("Cannot install shortcut handler (%d)", status)
    }
  }

  func update(_ shortcut: Shortcut?) -> Bool {
    if current == shortcut { return true }
    if let registration {
      guard UnregisterEventHotKey(registration) == noErr else { return false }
      self.registration = nil
      current = nil
    }
    guard let shortcut else { return true }
    nextID &+= 1
    let key = EventHotKeyID(signature: Self.signature, id: nextID)
    guard handler != nil,
      RegisterEventHotKey(
        UInt32(shortcut.code), shortcut.carbonFlags, key, GetApplicationEventTarget(), 0,
        &registration) == noErr,
      registration != nil
    else { return false }
    current = shortcut
    return true
  }

  func close() {
    _ = update(nil)
    guard let handler, RemoveEventHandler(handler) == noErr else { return }
    self.handler = nil
    Unmanaged.passUnretained(self).release()
  }
}
