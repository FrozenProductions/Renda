import SwiftUI

struct SpeedScale: View {
  @Binding var settings: Autoclicker
  @GestureState private var isDragging = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
  private let inset = 11.0

  var body: some View {
    GeometryReader { proxy in
      let length = max(1, proxy.size.width - 2 * inset)
      let center = proxy.size.height / 2
      let divisions = settings.unit.ticks.count - 1
      let spacing = length / Double(divisions)
      let selected = settings.selectedTick
      let position = Double(selected) * spacing
      ZStack {
        Canvas { context, _ in
          for index in 0...divisions {
            let x = Double(index) * spacing
            let height = index.isMultiple(of: 6) ? 25.0 : 14.0
            let tick = CGRect(
              x: inset + x - 1.25, y: center - height / 2, width: 2.5, height: height)
            context.fill(
              Path(roundedRect: tick, cornerRadius: 1.25),
              with: .color(index <= selected ? Color.renda : .primary.opacity(0.19)))
          }
        }
        Capsule()
          .fill(reduceTransparency ? .white : .white.opacity(0.18))
          .frame(width: 18, height: 36)
          .glassEffect(.regular.interactive(), in: .capsule)
          .overlay {
            Capsule().fill(Color.renda).frame(width: 3, height: 18)
          }
          .shadow(color: .black.opacity(0.15), radius: 3, y: 1)
          .scaleEffect(isDragging ? 1.12 : 1)
          .animation(reduceMotion ? nil : .snappy(duration: 0.15), value: isDragging)
          .position(x: inset + position, y: center)
      }
      .contentShape(.rect)
      .gesture(
        DragGesture(minimumDistance: 0)
          .updating($isDragging) { _, state, _ in state = true }
          .onChanged { event in
            var next = settings
            next.snap(to: (event.location.x - inset) / length)
            if next != settings { settings = next }
          })
    }
    .frame(height: 42)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Click rate")
    .accessibilityValue("\(settings.displayValue(for: settings.unit)) \(settings.unit.rawValue)")
    .accessibilityAdjustableAction { settings.moveTick(by: $0 == .increment ? 1 : -1) }
  }
}
