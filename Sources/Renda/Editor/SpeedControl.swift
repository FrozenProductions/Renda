import SwiftUI

struct SpeedControl: View {
  @Environment(Workspace.self) private var workspace
  @Binding var settings: Autoclicker
  @State private var draft = ""
  @State private var isEditing = false
  @FocusState private var hasFocus: Bool

  private var value: String { settings.displayValue(for: settings.unit) }

  private var equivalent: String {
    if settings.unit == .cps {
      return "\(settings.displayValue(for: .milliseconds)) ms between clicks"
    }
    return "\(settings.displayValue(for: .cps)) clicks per second"
  }

  var body: some View {
    VStack(spacing: 0) {
      ChoiceStrip(name: "Speed unit", selection: $settings.unit, choices: Autoclicker.Unit.allCases)
        .help("Clicks per second or milliseconds between clicks")
      Button {
        draft = value
        isEditing = true
      } label: {
        Text(value)
          .font(.system(size: 52, weight: .semibold, design: .rounded))
          .monospacedDigit().lineLimit(1).minimumScaleFactor(0.55)
          .frame(maxWidth: .infinity, minHeight: 62)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Edit speed")
      .accessibilityValue("\(value) \(settings.unit.rawValue)")
      .help("Click to enter an exact value")
      .popover(isPresented: $isEditing) { editor }
      .onChange(of: isEditing) { _, editing in workspace.isEditingSpeed = editing }
      .onDisappear { workspace.isEditingSpeed = false }
      .padding(.horizontal, 10).padding(.top, 8)
      Text(equivalent).font(.callout.monospacedDigit()).foregroundStyle(.secondary)
      SpeedScale(settings: $settings)
        .padding(.top, 16)
    }
  }

  private var input: Double? {
    guard let number = try? Double(draft, format: .number),
      settings.unit != .milliseconds || number.rounded() == number,
      settings.range.contains(number)
    else { return nil }
    return number
  }

  private var editor: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(settings.unit == .cps ? "Clicks per second" : "Milliseconds between clicks").font(
        .headline)
      HStack {
        TextField("Speed", text: $draft).focused($hasFocus).frame(width: 100)
        Button("Set") {
          if let input {
            if draft != value { settings.speed = input }
            isEditing = false
          }
        }.keyboardShortcut(.defaultAction).disabled(input == nil)
      }
      if input == nil {
        Text(
          settings.unit == .cps ? "Use 0.017–100 CPS" : "Use whole milliseconds from 10 to 60,000"
        )
        .foregroundStyle(.secondary)
      }
    }.padding(16).onAppear { hasFocus = true }
  }
}
