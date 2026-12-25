import SwiftUI

@main
struct RendaApp: App {
  @State private var workspace = Workspace()

  var body: some Scene {
    Window("Renda", id: "clicker") {
      ClickerEditor(workspace: workspace)
        .environment(workspace)
        .containerBackground(.regularMaterial, for: .window)
        .onReceive(
          NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
        ) { _ in
          workspace.refreshAccess()
        }
        .onReceive(
          NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)
        ) { _ in
          workspace.close()
        }
    }
    .windowStyle(.hiddenTitleBar)
    .windowResizability(.contentSize)
    .defaultPosition(.center)
    .commands { CommandGroup(replacing: .newItem) {} }

    MenuBarExtra("Renda", systemImage: workspace.isClicking ? "stop.circle.fill" : "computermouse")
    {
      StatusMenu(workspace: workspace)
    }
  }
}
