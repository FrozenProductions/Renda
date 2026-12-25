import AppKit
import Observation

@MainActor @Observable
final class Workspace {
  private static let preferenceKey = "autoclicker"
  private let hotKey = HotKey()
  private var playback: Task<Void, Never>?
  private(set) var countdown = 0
  private(set) var hasAccess = AXIsProcessTrusted()
  private(set) var shortcutUnavailable = false
  var isClicking: Bool { playback != nil }
  var isShortcutPaused = false { didSet { refreshShortcut() } }
  var isEditingSpeed = false { didSet { refreshShortcut() } }
  private var canRegister: Bool {
    hasAccess && !isRecording && !isEditingSpeed && !isShortcutPaused
  }
  var canStart: Bool {
    canRegister && !isClicking && clicker.shortcut != nil && !shortcutUnavailable
  }
  var isRecording = false { didSet { refreshShortcut() } }
  var message: String?
  var clicker = Autoclicker() {
    didSet {
      do {
        UserDefaults.standard.set(try JSONEncoder().encode(clicker), forKey: Self.preferenceKey)
      } catch { message = error.localizedDescription }
      if oldValue.shortcut != clicker.shortcut { refreshShortcut() }
    }
  }

  init() {
    let defaults = UserDefaults.standard
    // Copy only the previous app's clicker preferences, once per installation.
    if defaults.data(forKey: Self.preferenceKey) == nil,
      let previous = defaults.persistentDomain(forName: "local.dayte.Kuri")?[Self.preferenceKey]
        as? Data
    {
      defaults.set(previous, forKey: Self.preferenceKey)
    }
    if let data = defaults.data(forKey: Self.preferenceKey) {
      do { clicker = try JSONDecoder().decode(Autoclicker.self, from: data) } catch {
        message = "Couldn’t load clicker settings. \(error.localizedDescription)"
      }
    }
    hotKey.onRelease = { [weak self] in self?.toggleClicker(manual: false) }
    hotKey.install()
    refreshShortcut()
  }

  func refreshAccess() {
    hasAccess = AXIsProcessTrusted()
    refreshShortcut()
  }

  private func refreshShortcut() {
    guard !isClicking else { return }
    shortcutUnavailable = !hotKey.update(canRegister ? clicker.shortcut : nil)
  }

  func requestAccess() {
    refreshAccess()
    guard !hasAccess else { return }
    if let url = URL(
      string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    {
      NSWorkspace.shared.open(url)
    }
  }

  func toggleClicker(manual: Bool = true) {
    if isClicking {
      stop()
      return
    }
    refreshAccess()
    guard canStart else { return }
    playback = Task { [clicker] in
      defer {
        countdown = 0
        playback = nil
        refreshAccess()
      }
      do {
        if manual {
          for remaining in (1...3).reversed() {
            countdown = remaining
            try await Task.sleep(for: .seconds(1))
          }
          countdown = 0
        }
        try await Playback.waitForRelease()
        try await clicker.repeatClicks { button in
          guard AXIsProcessTrusted() else { throw Playback.Failure.access }
          try Playback.click(button)
        }
      } catch is CancellationError {
        return
      } catch { message = error.localizedDescription }
    }
  }

  func stop() { playback?.cancel() }

  func close() {
    stop()
    hotKey.close()
  }
}
