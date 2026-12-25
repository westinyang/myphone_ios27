import Foundation

enum DialKey: String, CaseIterable, Identifiable, Sendable {
    case one = "1"
    case two = "2"
    case three = "3"
    case four = "4"
    case five = "5"
    case six = "6"
    case seven = "7"
    case eight = "8"
    case nine = "9"
    case star = "*"
    case zero = "0"
    case hash = "#"

    var id: String { rawValue }

    var caption: String? {
        switch self {
        case .two: "ABC"
        case .three: "DEF"
        case .four: "GHI"
        case .five: "JKL"
        case .six: "MNO"
        case .seven: "PQRS"
        case .eight: "TUV"
        case .nine: "WXYZ"
        case .zero: "+"
        default: nil
        }
    }

    /// The system keypad uses the dedicated SF Symbols for these two keys.
    /// Their shapes are not the small ASCII asterisk or the text hash sign.
    var symbolName: String? {
        switch self {
        case .star: "asterisk"
        case .hash: "number"
        default: nil
        }
    }

    var accessibilityIdentifier: String {
        switch self {
        case .star: "key-star"
        case .hash: "key-hash"
        case .zero: "key-0"
        default: "key-\(rawValue)"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .star: "星号"
        case .hash: "井号"
        case .zero: "0，长按输入加号"
        default: rawValue
        }
    }

    static let rows: [[DialKey]] = [
        [.one, .two, .three],
        [.four, .five, .six],
        [.seven, .eight, .nine],
        [.star, .zero, .hash],
    ]
}
