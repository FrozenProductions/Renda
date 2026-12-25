import SwiftUI

struct ShortcutButton: View {
  @Binding var shortcut: Shortcut?
  @Environment(Workspace.self) private var workspace
  @State private var isPresented = false
  @State private var monitor: Any?

  var body: some View {
    Button(shortcut?.label ?? "Set Shortcut") { isPresented = true }
      .font(.body.weight(.medium))
      .buttonStyle(.plain)
      .padding(.horizontal, 12).frame(height: 27)
      .background(.primary.opacity(0.08), in: .capsule)
      .disabled(workspace.isClicking)
      .sheet(isPresented: $isPresented) {
        VStack(spacing: 16) {
          Image(systemName: "keyboard").font(.largeTitle).foregroundStyle(.secondary)
          Text("Press a shortcut").font(.title2.bold())
          Text(
            "Press a single key or a combination. It replaces normal typing for that shortcut across apps until paused."
          )
          .foregroundStyle(.secondary)
          HStack {
            if shortcut != nil {
              Button("Clear") {
                shortcut = nil
                isPresented = false
              }
            }
            Spacer()
            Button("Cancel") { isPresented = false }
          }
        }
        .multilineTextAlignment(.center).padding(20).frame(width: 300)
        .onAppear {
          workspace.isRecording = true
          monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if !event.isARepeat {
              shortcut = Shortcut(event: event)
              isPresented = false
            }
            return nil
          }
        }
        .onDisappear {
          if let monitor { NSEvent.removeMonitor(monitor) }
          monitor = nil
          workspace.isRecording = false
        }
      }
  }
}
