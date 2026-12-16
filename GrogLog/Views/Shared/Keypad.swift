import SwiftUI

/// What a figure measures, which sets how the keypad takes it and how it is shown.
nonisolated enum Quantity: Equatable {
    case strength
    /// Units of alcohol, up to as many as the drink could hold.
    case units(max: Double = 999.9)
    case dailyUnits(canBeZero: Bool)
    case millilitres
    /// An amount in a currency, by its code.
    case money(String)

    var decimals: Int {
        switch self {
        case .strength, .units, .dailyUnits: 1
        case .millilitres: 0
        case .money(let code): Self.minorDigits(code)
        }
    }

    var maximum: Double {
        switch self {
        case .strength: 100
        case .units(let max): max
        case .dailyUnits: 999.9
        case .millilitres: 9_999
        case .money: 999_999_999 / scale
        }
    }

    /// A drink can be free and a goal can be to stop, but a drink has a size and a strength.
    var allowsZero: Bool {
        switch self {
        case .money: true
        case .dailyUnits(let canBeZero): canBeZero
        case .strength, .units, .millilitres: false
        }
    }

    /// Keypad steps per whole one: 100 for pounds in pence, 10 for tenths of a unit.
    var scale: Double { pow(10, Double(decimals)) }

    /// The figure without its unit. Money carries its symbol, which goes before or after depending on the locale.
    func figure(_ value: Double) -> String {
        switch self {
        case .money(let code): value.money(code)
        default: value.formatted(.number.precision(.fractionLength(decimals)))
        }
    }

    var suffix: String {
        switch self {
        case .strength: "% ABV"
        case .units: " u"
        case .dailyUnits: " u/day"
        case .millilitres: " ml"
        case .money: ""
        }
    }

    func text(_ value: Double) -> String { figure(value) + suffix }

    /// Two for pence and cents, none for yen and won, which have no minor unit.
    private static func minorDigits(_ code: String) -> Int {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        return formatter.maximumFractionDigits
    }
}

/// A figure being keyed in. Digits fill from the smallest place up, as on a card terminal, so 4, 6 is 4.6% and 6, 5, 0
/// is £6.50 without a decimal point. The first digit replaces the figure it opened on.
nonisolated struct KeypadEntry: Equatable {
    private let original: Double
    private var steps: Int
    /// Whether a key has been pressed. Until then the figure is the one it opened on, unrounded.
    private(set) var isEdited = false

    init(_ value: Double, as quantity: Quantity) {
        original = value
        steps = Int((value * quantity.scale).rounded())
    }

    func value(as quantity: Quantity) -> Double {
        isEdited ? Double(steps) / quantity.scale : original
    }

    /// Adds a digit at the end, or "00". One that would take the figure past its maximum is ignored.
    mutating func press(_ key: String, as quantity: Quantity) {
        guard let next = Int((isEdited ? String(steps) : "") + key),
              Double(next) <= quantity.maximum * quantity.scale + 0.001 else { return }
        steps = next
        isEdited = true
    }

    mutating func delete() {
        steps /= 10
        isEdited = true
    }

    func isValid(as quantity: Quantity) -> Bool {
        quantity.allowsZero || value(as: quantity) > 0
    }
}

/// The figure being keyed in, large, over the keys that change it. The keys are the app's own: there is no text field,
/// so no cursor to place.
struct Keypad: View {
    let label: String
    let quantity: Quantity
    @Binding var entry: KeypadEntry
    @ScaledMetric(relativeTo: .largeTitle) private var size = 60.0

    var body: some View {
        let value = entry.value(as: quantity)
        VStack(spacing: 20) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(quantity.figure(value))
                    .font(.system(size: size, weight: .bold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText())
                    // The figure it opened on is dimmed, since the next digit replaces it.
                    .foregroundStyle(entry.isEdited ? .primary : .secondary)
                if !quantity.suffix.isEmpty {
                    Text(quantity.suffix.trimmingCharacters(in: .whitespaces)).font(.title2).foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .frame(maxWidth: .infinity)
            .animation(.snappy(duration: 0.15), value: entry)
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(quantity.text(value))
            .accessibilityAddTraits(.updatesFrequently)

            Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                ForEach([["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"]], id: \.self) { row in
                    GridRow { ForEach(row, id: \.self, content: key) }
                }
                GridRow {
                    if quantity.decimals == 2 { key("00") } else { Color.clear.frame(height: 1) }
                    key("0")
                    Button { entry.delete() } label: {
                        Image(systemName: "delete.left").modifier(KeyFace())
                    }
                    .buttonRepeatBehavior(.enabled)
                    .accessibilityLabel("Delete")
                }
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: entry)
    }

    private func key(_ digits: String) -> some View {
        Button { entry.press(digits, as: quantity) } label: { Text(digits).modifier(KeyFace()) }
    }
}

private struct KeyFace: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title.weight(.medium))
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Color(.tertiarySystemFill), in: .rect(cornerRadius: 16))
            .contentShape(.rect)
    }
}

/// A labelled figure that opens the keypad when tapped. The value changes once, when the keypad is done with, so
/// whatever follows from it never sees a half-typed number.
struct NumberRow: View {
    let label: String
    @Binding var value: Double
    let quantity: Quantity
    @State private var isEditing = false

    init(_ label: String, value: Binding<Double>, as quantity: Quantity) {
        self.label = label
        _value = value
        self.quantity = quantity
    }

    var body: some View {
        Button { isEditing = true } label: {
            LabeledContent {
                // Shaped as the date and time pickers' values, which sit in the same forms.
                Text(quantity.text(value))
                    .monospacedDigit()
                    .foregroundStyle(Color.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.tertiarySystemFill), in: .capsule)
            } label: {
                Text(label).foregroundStyle(Color.primary)
            }
            .contentShape(.rect)
        }
        .sheet(isPresented: $isEditing) {
            KeypadSheet(label: label, quantity: quantity, value: $value)
        }
    }
}

private struct KeypadSheet: View {
    let label: String
    let quantity: Quantity
    @Binding var value: Double
    @State private var entry: KeypadEntry
    @Environment(\.dismiss) private var dismiss

    init(label: String, quantity: Quantity, value: Binding<Double>) {
        self.label = label
        self.quantity = quantity
        _value = value
        _entry = State(initialValue: KeypadEntry(value.wrappedValue, as: quantity))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Keypad(label: label, quantity: quantity, entry: $entry)
                    Button {
                        if entry.isEdited { value = entry.value(as: quantity) }
                        dismiss()
                    } label: {
                        Text("Done").fontWeight(.semibold).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(!entry.isValid(as: quantity))
                }
                .padding(.horizontal, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
            .navigationTitle(label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
            }
        }
        .presentationDetents([.height(520)])
    }
}
