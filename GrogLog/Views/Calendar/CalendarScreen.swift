import GRDBQuery
import SwiftUI

struct CalendarScreen: View {
    let ledger: Ledger
    let reselects: Int
    @Environment(Prefs.self) private var prefs
    @State private var position = ScrollPosition(edge: .bottom)
    /// Counts the streak's rises, so its leaf bounces when it grows and not when it is broken.
    @State private var rises = 0

    var body: some View {
        let calendar = ledger.clock.calendar
        let thisMonth = ledger.today.monthStart
        let twoBack = ((thisMonth - 1).monthStart - 1).monthStart
        let first = min((ledger.firstDay ?? thisMonth).monthStart, twoBack)
        let months = sequence(first: first) { $0 + $0.daysInMonth }.prefix { $0 <= thisMonth }

        ScrollView {
            LazyVStack(spacing: 32) {
                ForEach(Array(months), id: \.self) { month in
                    MonthGrid(month: month, ledger: ledger, goal: prefs.goal)
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .defaultScrollAnchor(.bottom)
        .scrollPosition($position)
        // Runs a turn later than the system's own scroll to the top, so this one wins.
        .onChange(of: reselects) { Task { withAnimation { position.scrollTo(edge: .bottom) } } }
        .safeAreaInset(edge: .top, spacing: 0) {
            WeekdayHeader(calendar: calendar)
        }
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: ledger.dryStreak()) { old, new in if new > old { rises += 1 } }
        .toolbar {
            let streak = ledger.dryStreak()
            if streak > 0 {
                ToolbarItem(placement: .topBarTrailing) {
                    Label("\(streak)-day dry streak", systemImage: "leaf.fill")
                        .labelStyle(.titleAndIcon)
                        .contentTransition(.numericText(value: Double(streak)))
                        .symbolEffect(.bounce, value: rises)
                        .animation(.snappy, value: streak)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.dry)
                }
            }
        }
        .navigationDestination(for: DayKey.self) { DayPager(day: $0) }
    }
}

private struct WeekdayHeader: View {
    let calendar: Calendar

    var body: some View {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let offset = calendar.firstWeekday - 1
        HStack {
            ForEach(0..<7, id: \.self) { index in
                Text(symbols[(index + offset) % 7])
                    .frame(maxWidth: .infinity)
            }
        }
        .font(.caption.weight(.semibold))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .foregroundStyle(.secondary)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

private struct MonthGrid: View {
    let month: DayKey
    let ledger: Ledger
    let goal: Goal

    var body: some View {
        let calendar = ledger.clock.calendar
        let days = Array(month...(month + month.daysInMonth - 1))
        let offset = (month.weekday - calendar.firstWeekday + 7) % 7
        let units = days.reduce(0) { $0 + ledger.totals(on: $1).units }
        let dry = days.filter { ledger.status(on: $0) == .alcoholFree }.count

        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(month.date(in: calendar).formatted(.dateTime.month(.wide).year()))
                    .font(.title2.bold())
                Spacer()
                Text("\(units.unitsText) u · \(dry) dry")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            LazyVGrid(columns: Array(repeating: GridItem(spacing: 5), count: 7), spacing: 5) {
                ForEach(0..<offset, id: \.self) { _ in Color.clear }
                ForEach(days, id: \.self) { day in
                    let index = offset + month.distance(to: day)
                    DayCell(
                        day: day,
                        place: index % 7 + index / 7,
                        status: ledger.status(on: day),
                        units: ledger.totals(on: day).units,
                        budget: ledger.dailyBudget(on: day, goal: goal),
                        limit: ledger.heatLimit(on: day, goal: goal),
                        isToday: day == ledger.today
                    )
                }
            }
            // Seven to a row leaves no room past this size; VoiceOver reads each day in full.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }
}

/// One day, on the handful of values it shows. The ledger changes on every commit, and a cell that took it would
/// be re-evaluated on each; a few years of history is a thousand cells, and a commit changes at most one.
private struct DayCell: View, Equatable {
    let day: DayKey
    /// Column plus row, the order the alcohol-free days glisten in.
    let place: Int
    let status: DayStatus
    let units: Double
    let budget: Double?
    /// What the colour is judged against, which with no goal is the guideline rather than a budget.
    let limit: Double?
    let isToday: Bool
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiate
    @Environment(\.databaseContext) private var database
    @Environment(Prefs.self) private var prefs
    @Environment(Celebration.self) private var celebration

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.day == rhs.day && lhs.status == rhs.status && lhs.units == rhs.units && lhs.budget == rhs.budget && lhs.limit == rhs.limit && lhs.isToday == rhs.isToday
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        let fill: Color = switch status {
        case .drank: Color.heat(units: units, budget: limit)
        case .alcoholFree: .dry
        default: .clear
        }

        let cell = VStack(spacing: 0) {
            Text("\(day.components.day)")
                .font(.caption2.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(status == .drank || status == .alcoholFree ? 0.85 : 0.6)
                .overlay(alignment: .trailing) {
                    if differentiate, status == .drank, let symbol = HeatBand(units: units, budget: limit).symbol {
                        Image(systemName: symbol).font(.caption2.bold())
                    }
                }
            Spacer(minLength: 0)
            switch status {
            case .drank:
                Text(units.unitsText)
                    .font(.system(.callout, design: .rounded, weight: .bold))
                    .minimumScaleFactor(0.7)
            case .alcoholFree:
                Image(systemName: "leaf.fill").font(.callout)
            case .unlogged:
                Image(systemName: "questionmark").font(.caption).foregroundStyle(.tertiary)
            default:
                EmptyView()
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(status == .drank || status == .alcoholFree ? .white : .primary)
        .padding(5)
        .frame(height: 56)
        .background(shape.fill(fill.gradient))
        .modifier(Glisten(shape: shape, place: place, on: status == .alcoholFree))
        .overlay {
            if isToday {
                shape.strokeBorder(Color.grog, lineWidth: 2.5)
            } else if status == .unlogged {
                shape.strokeBorder(.secondary.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            } else if status == .future || status == .untracked {
                shape.strokeBorder(.quaternary, lineWidth: 1)
            }
        }
        .contentShape(shape)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.date(in: prefs.clock.calendar).formatted(.dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue(spoken)

        switch status {
        case .future:
            cell.opacity(0.5)
        case .drank:
            // Nothing to offer a day with drinks on it, and an empty menu still lifts the cell on a long press.
            NavigationLink(value: day) { cell }.buttonStyle(.plain)
        case .alcoholFree:
            NavigationLink(value: day) { cell }
                .buttonStyle(.plain)
                .contextMenu {
                    Button("Not alcohol-free", systemImage: "xmark") { database.logbook(prefs).setAlcoholFree(false, on: day) }
                }
        case .today, .unlogged, .untracked:
            NavigationLink(value: day) { cell }
                .buttonStyle(.plain)
                .contextMenu {
                    Button("Alcohol-free", systemImage: "leaf") { database.logbook(prefs).markAlcoholFree(on: day, celebration) }
                }
        }
    }

    private var spoken: String {
        switch status {
        case .drank: "\(units.unitsText) units\(budget.map { ", \(HeatBand(units: units, budget: $0).spoken)" } ?? "")"
        case .alcoholFree: "Alcohol-free"
        case .unlogged: "Not logged"
        case .today: "Nothing logged yet"
        case .future, .untracked: ""
        }
    }
}
