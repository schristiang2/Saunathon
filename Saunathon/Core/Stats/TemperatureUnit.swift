import Foundation

enum TemperatureUnit: String, CaseIterable, Identifiable {
    case fahrenheit
    case celsius

    var id: Self { self }

    var symbol: String { self == .fahrenheit ? "°F" : "°C" }

    /// Range offered by the wheel picker.
    var range: ClosedRange<Int> { self == .fahrenheit ? 120...230 : 49...110 }

    /// Default value for the picker when nothing is known yet.
    var defaultValue: Int { self == .fahrenheit ? 185 : 85 }

    func display(fromFahrenheit f: Int) -> Int {
        switch self {
        case .fahrenheit: return f
        case .celsius: return Int((Double(f - 32) * 5 / 9).rounded())
        }
    }

    func toFahrenheit(_ value: Int) -> Int {
        switch self {
        case .fahrenheit: return value
        case .celsius: return Int((Double(value) * 9 / 5 + 32).rounded())
        }
    }

    /// Converts a value shown in `self` to the same temperature in `other`.
    func convert(_ value: Int, to other: TemperatureUnit) -> Int {
        other.display(fromFahrenheit: toFahrenheit(value))
    }
}
