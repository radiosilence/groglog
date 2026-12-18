import Charts
import SwiftUI

/// Running units through the day, against the two days before it and the average day of the week before. Takes the window's
/// drinks from the screen, which fetches them once for both.
struct DayChart: View {
    let day: DayKey
    let ledger: Ledger
    let budget: Double?
    /// The last timeline tick; only there to move the "now" marker along. Drawing uses the real time, so a drink
    /// logged between ticks shows at once.
    let tick: Date
    let pours: [Entry]

    var body: some View {
        let clock = ledger.clock
        let yesterday = day - 1
        let dayBefore = day - 2
        let now = Date.now
        let nowHour = day == ledger.today ? clock.hours(now, into: day) : nil
        var hours = HourCounter(clock)
        let firstHour = pours
            .filter { $0.day == day.number || $0.day == yesterday.number || $0.day == dayBefore.number }
            .map { hours.hours($0.timestamp, into: $0.dayKey) }
            .min()
        let from = max(0, min(10, (firstHour ?? 10) - 1).rounded(.down))

        let yesterdayLogged = ledger.isLogged(yesterday)
        let series = [
            Series(name: day == ledger.today ? "Today" : day.date(in: clock.calendar).formatted(.dateTime.weekday(.abbreviated)), color: .grog, points: ledger.cumulative(pours, on: day, from: from, through: nowHour ?? 24)),
            Series(name: day == ledger.today ? "Yesterday" : yesterday.date(in: clock.calendar).formatted(.dateTime.weekday(.abbreviated)), color: .gray.opacity(0.6), points: yesterdayLogged ? ledger.cumulative(pours, on: yesterday, from: from) : []),
            // Named by its weekday, which is easier to place than "two days ago".
            Series(name: dayBefore.date(in: clock.calendar).formatted(.dateTime.weekday(.abbreviated)), color: .gray.opacity(0.25),
                   points: ledger.isLogged(dayBefore) ? ledger.cumulative(pours, on: dayBefore, from: from) : []),
            // The line is smoothed; the figure above the chart is the real mean by that time.
            Series(name: "Week avg", color: .dry, points: ledger.averageCumulative(pours, over: ledger.weekBefore(day), from: from), dashed: true,
                   figures: ledger.averageCumulative(pours, over: ledger.weekBefore(day), from: from, smoothed: false)),
        ]
        let at = nowHour ?? 24

        VStack(alignment: .leading, spacing: 10) {
            LegendRow(spacing: 14) {
                Text(nowHour == nil ? "End of day" : "By \(now.formatted(.dateTime.hour().minute()))")
                    .foregroundStyle(.secondary)
                ForEach(series) { s in
                    if let value = s.value(at: at) {
                        Text("\(value.unitsText)")
                            .foregroundStyle(s.color)
                            .fontWeight(s.id == series.first?.id ? .bold : .regular)
                    }
                }
            }
            .font(.subheadline.monospacedDigit())

            DayPlot(
                series: series,
                budget: budget,
                nowHour: nowHour,
                from: from,
                hours: stride(from: from, through: 24, by: 3).map { (x: $0, label: clock.hourLabel($0)) }
            )

            LegendRow {
                ForEach(series.filter { !$0.points.isEmpty }) { s in
                    LegendKey(label: s.name, color: s.color, dashed: s.dashed)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

/// The chart alone, on plain values, so it is laid out again only when one of them changes. A chart's content
/// is a closure, which cannot be compared, so anything holding one is rebuilt whenever its parent is, and the
/// parent here is rebuilt on every commit.
private struct DayPlot: View, Equatable {
    let series: [Series]
    let budget: Double?
    let nowHour: Double?
    let from: Double
    let hours: [(x: Double, label: String)]

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.series == rhs.series && lhs.budget == rhs.budget && lhs.nowHour == rhs.nowHour && lhs.from == rhs.from
            && lhs.hours.map(\.x) == rhs.hours.map(\.x) && lhs.hours.map(\.label) == rhs.hours.map(\.label)
    }

    var body: some View {
        let top = max(2, budget ?? 0, series.flatMap(\.points).map(\.units).max() ?? 0) * 1.1
        let figures: [String] = series.compactMap { s in
            guard let value = s.value(at: nowHour ?? 24) else { return nil }
            return "\(s.name) \(value.unitsText) units"
        }
        let spoken = (figures + [budget.map { "budget \($0.unitsText)" }].compactMap(\.self)).joined(separator: ", ")
        Chart {
            ForEach(series.reversed()) { s in
                ForEach(s.points) { point in
                    LineMark(x: .value("Hour", point.x), y: .value("Units", point.units), series: .value("Series", s.name))
                        .interpolationMethod(s.dashed ? .linear : .stepEnd)
                        .foregroundStyle(s.color)
                        .lineStyle(StrokeStyle(lineWidth: s.id == series.first?.id ? 3 : 2, lineCap: .round, dash: s.dashed ? [4, 4] : []))
                }
            }
            ForEach(series[0].points) { point in
                AreaMark(x: .value("Hour", point.x), yStart: .value("Units", 0), yEnd: .value("Units", point.units))
                    .interpolationMethod(.stepEnd)
                    .foregroundStyle(LinearGradient(colors: [Color.grog.opacity(0.35), Color.grog.opacity(0.02)], startPoint: .top, endPoint: .bottom))
            }
            if let budget {
                RuleMark(y: .value("Budget", budget))
                    .foregroundStyle(Color.over.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                    .annotation(position: .top, alignment: .leading) {
                        Text("budget").font(.caption2).foregroundStyle(Color.over)
                    }
            }
            if let nowHour {
                RuleMark(x: .value("Now", nowHour))
                    .foregroundStyle(Color.secondary.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
            }
        }
        .chartXScale(domain: from...24)
        .chartYAxis { AxisMarks(position: .leading) }
        .chartYScale(domain: 0...top)
        .chartXAxis {
            AxisMarks(values: hours.map(\.x)) { value in
                AxisGridLine()
                AxisValueLabel { Text(hours.first { $0.x == value.as(Double.self) }?.label ?? "") }
            }
        }
        .frame(height: 200)
        // The marks are points along running totals, which read out one by one as a list of fractions of an hour; where
        // each line stands now says more.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Running total through the day")
        .accessibilityValue(spoken)
    }
}

private struct Series: Identifiable, Equatable {
    let name: String
    let color: Color
    let points: [CurvePoint]
    var dashed = false
    /// What the header reads the value from, when that isn't the drawn line.
    var figures: [CurvePoint]? = nil
    var id: String { name }

    func value(at hour: Double) -> Double? {
        let points = figures ?? points
        guard !points.isEmpty else { return nil }
        return points.last { $0.x <= hour }?.units ?? 0
    }
}
