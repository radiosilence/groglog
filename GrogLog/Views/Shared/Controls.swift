import SwiftUI

/// A row of pill buttons for picking one of a few values.
struct ChipRow<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value
    /// An unavailable option stays on the row, greyed out. Removing it would leave a gap that reads as
    /// a missing feature, with no indication of what the option was.
    var isEnabled: (Value) -> Bool = { _ in true }
    /// The selected chip's colour, for a row that also serves as a chart's key.
    var tint: (Value) -> Color = { _ in .grog }
    let label: (Value) -> String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(options, id: \.self) { option in
                    Button(label(option)) { selection = option }
                        .buttonStyle(.bordered)
                        .tint(option == selection ? tint(option) : .secondary)
                        .fontWeight(option == selection ? .semibold : .regular)
                        .disabled(!isEnabled(option))
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }
}
