import SwiftUI

struct StatusMenu: View {
  let workspace: Workspace
  @Environment(\.openWindow) private var openWindow

  var body: some View {
    if workspace.isClicking {
      Button("Stop Clicking", action: workspace.stop)
    } else if !workspace.hasAccess {
      Button("Enable Accessibility…", action: workspace.requestAccess)
    } else {
      Button("Start in 3 Seconds") { workspace.toggleClicker() }
        .disabled(!workspace.canStart)
    }
    if let shortcut = workspace.clicker.shortcut, !workspace.isClicking {
      Button(
        workspace.isShortcutPaused
          ? "Resume Shortcut (\(shortcut.label))" : "Pause Shortcut (\(shortcut.label))"
      ) {
        workspace.isShortcutPaused.toggle()
      }
    }
    Button("Open Renda") {
      openWindow(id: "clicker")
      NSApp.activate()
    }
    Divider()
    Button("Quit Renda") { NSApp.terminate(nil) }.keyboardShortcut("q")
  }
}
