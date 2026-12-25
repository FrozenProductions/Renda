import SwiftUI

struct ChoiceStrip<Value: Hashable & RawRepresentable>: View where Value.RawValue == String {
  let name: String
  @Binding var selection: Value
  let choices: [Value]
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Namespace private var highlight

  var body: some View {
    HStack(spacing: 0) {
      ForEach(choices, id: \.self) { value in
        let selected = selection == value
        Button {
          withAnimation(reduceMotion ? nil : .snappy(duration: 0.18)) {
            selection = value
          }
        } label: {
          Text(value.rawValue)
            .font(.callout.weight(.medium))
            .foregroundStyle(selected ? .primary : .secondary)
            .padding(.horizontal, 11).frame(minWidth: 48, minHeight: 24)
            .background {
              if selected {
                Capsule().fill(.primary.opacity(0.12))
                  .overlay { Capsule().strokeBorder(.primary.opacity(0.07)) }
                  .matchedGeometryEffect(id: "choice", in: highlight)
              }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
      }
    }
    .fixedSize()
    .padding(2)
    .background(.black.opacity(0.075), in: .capsule)
    .accessibilityElement(children: .contain)
    .accessibilityLabel(name)
  }
}
