import Luminare
import SwiftUI

extension Color {
  static let renda = Color(red: 0.98, green: 0.34, blue: 0.18)
}

struct ClickerEditor: View {
  @Bindable var workspace: Workspace

  var body: some View {
    VStack(spacing: 0) {
      Text("Renda").font(.headline).frame(maxWidth: .infinity).frame(height: 32)
        .gesture(WindowDragGesture())
      SpeedControl(settings: $workspace.clicker)
        .disabled(workspace.isClicking)
        .padding(.top, 16).padding(.bottom, 18)
      VStack(spacing: 0) {
        LuminareCompose("Mouse button") {
          ChoiceStrip(
            name: "Mouse button", selection: $workspace.clicker.button,
            choices: Autoclicker.MouseButton.allCases)
        }
        Divider().padding(.horizontal, 12)
        LuminareCompose("Shortcut") {
          ShortcutButton(shortcut: $workspace.clicker.shortcut)
        }
      }
      .luminareMinHeight(46)
      .padding(.horizontal, 4)
      .background(.primary.opacity(0.045), in: .rect(cornerRadius: 16))
      .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(.primary.opacity(0.075)) }
      .disabled(workspace.isClicking)
      action.padding(.top, 16)
      Text(hint).font(.callout).foregroundStyle(.secondary)
        .multilineTextAlignment(.center).padding(.top, 10)
    }
    .frame(width: 304)
    .padding(.horizontal, 20).padding(.bottom, 18)
    .ignoresSafeArea(edges: .top)
    .alert(
      "Renda",
      isPresented: Binding(
        get: { workspace.message != nil }, set: { if !$0 { workspace.message = nil } })
    ) {
      Button("OK") {}
    } message: {
      Text(workspace.message ?? "")
    }
  }

  private var hint: String {
    if workspace.countdown > 0 { return "Move the pointer to your target." }
    if !workspace.hasAccess { return "Allow Renda to click in System Settings." }
    if workspace.isShortcutPaused { return "Shortcut paused for typing." }
    if workspace.shortcutUnavailable { return "Shortcut unavailable. Choose another." }
    guard let shortcut = workspace.clicker.shortcut else {
      return "Choose a shortcut to start and stop."
    }
    if workspace.isClicking { return "Press \(shortcut.label) to stop." }
    return "Press \(shortcut.label) to start immediately."
  }

  @ViewBuilder private var action: some View {
    if workspace.isClicking {
      primaryButton(
        workspace.countdown > 0 ? "Cancel (\(workspace.countdown))" : "Stop",
        symbol: "stop.fill", perform: workspace.stop)
    } else if !workspace.hasAccess {
      primaryButton("Enable Accessibility", symbol: "lock.open", perform: workspace.requestAccess)
    } else if workspace.isShortcutPaused {
      primaryButton("Resume Shortcut", symbol: "keyboard") { workspace.isShortcutPaused = false }
    } else {
      primaryButton("Start in 3 seconds", symbol: "play.fill") { workspace.toggleClicker() }
        .disabled(!workspace.canStart)
    }
  }

  private func primaryButton(_ title: String, symbol: String, perform: @escaping () -> Void)
    -> some View
  {
    Button(action: perform) {
      Label(title, systemImage: symbol).font(.body.weight(.semibold))
        .frame(maxWidth: .infinity, minHeight: 28)
    }
    .buttonStyle(.glassProminent).buttonBorderShape(.capsule)
    .controlSize(.large).tint(Color.renda)
  }
}
