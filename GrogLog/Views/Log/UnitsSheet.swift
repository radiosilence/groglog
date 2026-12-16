import GRDBQuery
import SwiftUI

/// Logs a bare number of units, for when the total is known but not the drinks.
struct UnitsSheet: View {
    let day: DayKey
    @Environment(\.databaseContext) private var database
    @Environment(\.dismiss) private var dismiss
    @Environment(Prefs.self) private var prefs
    @State private var entry = KeypadEntry(0, as: .units())
    @State private var time: Date

    init(day: DayKey, at time: Date) {
        self.day = day
        _time = State(initialValue: time)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Keypad(label: "Units", quantity: .units(), entry: $entry)
                    DatePicker("At", selection: Binding(get: { time }, set: { time = prefs.clock.resolve($0, into: day) }), displayedComponents: .hourAndMinute)
                    Text("Counts towards the day like any drink. Use it for totals from another app, or a night you did not log drink by drink.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
            .navigationTitle("Units")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Log", role: .confirm) {
                        database.logbook(prefs).logUnits(entry.value(as: .units()), at: time)
                        dismiss()
                    }
                    .disabled(!entry.isValid(as: .units()))
                }
            }
        }
        .presentationDetents([.height(580)])
    }
}
