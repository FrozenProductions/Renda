import Foundation

struct Autoclicker: Codable, Equatable {
  enum MouseButton: String, Codable, CaseIterable {
    case left = "Left"
    case middle = "Middle"
    case right = "Right"
  }

  enum Unit: String, Codable, CaseIterable {
    case cps = "CPS"
    case milliseconds = "ms"

    // Each group of six ends at a tall mark on the slider.
    var ticks: [Double] {
      switch self {
      case .cps:
        [
          1.0 / 60,
          0.1, 0.2, 0.3, 0.4, 0.5, 1,
          1.5, 2, 2.5, 3, 3.5, 4,
          5, 6, 7, 8, 9, 10,
          11, 12, 13, 14, 15, 16,
          17, 18, 19, 20, 21, 22,
          23, 24, 25, 26, 28, 30,
          32, 35, 38, 40, 45, 50,
          55, 60, 70, 80, 90, 100,
        ]
      case .milliseconds:
        [
          10,
          12, 14, 15, 16, 18, 20,
          25, 30, 35, 40, 45, 50,
          55, 60, 70, 75, 80, 100,
          110, 125, 150, 175, 200, 250,
          300, 333, 400, 500, 750, 1000,
          1250, 1500, 2000, 2500, 3000, 5000,
          6000, 7500, 10000, 12000, 15000, 20000,
          25000, 30000, 35000, 40000, 50000, 60000,
        ]
      }
    }
  }

  var shortcut: Shortcut?
  var button = MouseButton.left
  var unit = Unit.cps
  private(set) var delay = 100.0

  var speed: Double {
    get { unit == .cps ? 1000 / delay : delay }
    set {
      guard newValue.isFinite, newValue > 0 else { return }
      delay = min(60000, max(10, unit == .cps ? 1000 / newValue : newValue))
    }
  }

  var range: ClosedRange<Double> {
    unit == .cps ? (1.0 / 60)...100 : 10...60000
  }

  // Exact typed values keep their timing. The handle sits on the nearest mark.
  var selectedTick: Int {
    let ticks = unit.ticks
    let value = speed
    return ticks.indices.min { abs(ticks[$0] - value) < abs(ticks[$1] - value) } ?? 0
  }

  mutating func snap(to fraction: Double) {
    guard fraction.isFinite else { return }
    let ticks = unit.ticks
    let position = min(1, max(0, fraction)) * Double(ticks.count - 1)
    speed = ticks[Int(position.rounded())]
  }

  mutating func moveTick(by offset: Int) {
    let ticks = unit.ticks
    speed = ticks[min(ticks.count - 1, max(0, selectedTick + offset))]
  }

  // Keep the underlying interval exact when switching between display units.
  func displayValue(for unit: Unit) -> String {
    switch unit {
    case .milliseconds:
      return Int(delay.rounded()).formatted(.number.grouping(.never))
    case .cps:
      let cps = 1000 / delay
      return cps.formatted(
        .number.grouping(.never).precision(.fractionLength(0...(cps < 1 ? 3 : 1))))
    }
  }

  var interval: Duration { .milliseconds(min(60000, max(10, delay))) }

  @MainActor
  func repeatClicks(send: (MouseButton) throws -> Void) async throws {
    let clock = ContinuousClock()
    var next = clock.now
    while true {
      try Task.checkCancellation()
      try send(button)
      next += interval
      // Missed ticks should never turn into a burst of catch-up clicks.
      if next <= clock.now { next = clock.now + interval }
      try await clock.sleep(until: next, tolerance: .milliseconds(1))
    }
  }
}
