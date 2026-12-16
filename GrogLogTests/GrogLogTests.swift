import Foundation
import GRDB
import GrogLogCore
import Testing
import UniformTypeIdentifiers
@testable import GrogLog

private let london: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/London")!
    calendar.firstWeekday = 2
    return calendar
}()

private let clock = DayClock(rolloverHour: 5, calendar: london)

private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 0, _ min: Int = 0) -> Date {
    london.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
}

/// A fresh in-memory database with one drink, and a logbook over it.
private func logbook(drink: Drink = beer()) throws -> (Logbook, Drink) {
    let database = try AppDatabase.inMemory()
    let logbook = Logbook(writer: database.writer, clock: clock)
    try database.writer.write { try drink.insert($0) }
    return (logbook, drink)
}

private func ledger(_ logbook: Logbook) throws -> Ledger {
    Ledger(days: try logbook.writer.read { try Day.fetchAll($0) }, clock: clock)
}

private func entries(_ logbook: Logbook, _ days: ClosedRange<DayKey>) throws -> [Entry] {
    try logbook.writer.read { try EntriesRequest(days: days).fetch($0) }
}

private func beer(abv: Double = 5, ml: Double = 568) -> Drink {
    Drink(name: "Beer", category: .beer, abv: abv, vessel: .pint, volumeMl: ml, price: 5)
}

@Suite struct HeatTests {
    /// Over the budget is orange until twice it, and a day with no budget is never judged, however heavy.
    @Test func redIsKeptForTwiceTheBudget() {
        #expect(HeatBand(units: 4, budget: 4) == .within)
        #expect(HeatBand(units: 7.9, budget: 4) == .over)
        #expect(HeatBand(units: 8, budget: 4) == .wellOver)
        #expect(HeatBand(units: 20, budget: nil) == .unbudgeted)
        #expect(HeatBand(units: 20, budget: nil).symbol == nil)
    }
}

@Suite struct UnitsTests {
    @Test func pintOfFourPercentIsTwoAndAQuarterUnits() {
        #expect(abs(Units.of(ml: 568, abv: 4) - 2.272) < 0.001)
    }

    @Test func caloriesLandNearDrinkawaresFigures() {
        #expect(abs(Units.kcal(ml: 568, abv: 4, category: .beer) - 182) < 10)
        #expect(abs(Units.kcal(ml: 175, abv: 13, category: .redWine) - 159) < 10)
    }

    /// The constants are plain literals so they need no library to read; the core's values are what they must match.
    @Test func constantsMatchTheCore() {
        #expect(Units.weeklyGuideline == unitsWeeklyGuideline())
        #expect(Units.unitMl == unitsUnitMl())
        #expect(Units.standardDrinkMl == unitsStandardDrinkMl())
    }

    @Test func goalFiguresMatchTheCore() {
        let core = goalStandards()
        #expect(Goal.safeDailyCut == core.safeDailyCut)
        #expect(Goal.slowerAboveWeekly == core.slowerAboveWeekly)
        #expect(Goal.assistedWithdrawalWeekly == core.assistedWithdrawalWeekly)
        #expect(Goal.stopFrom == core.stopFrom)
        #expect(Goal.inpatientWeekly == core.inpatientWeekly)
        #expect(Goal.standardCut == core.standardCut)
        #expect(Goal.periods.map { Int64($0.days) } == core.periods)
        #expect(Goal.unitCuts == core.unitCuts)
    }
}

@Suite struct ServeSizeTests {
    @Test func aCatalogueSizeOutsideTheTypesSizesIsOffered() {
        let bottle = ServeSize(.wineBottle, 750)
        #expect(!DrinkCategory.fortified.serves.contains(bottle))
        let buckfast = Drink(name: "Buckfast", category: .fortified, abv: 15, vessel: .wineGlass, volumeMl: 50)
        let sizes = buckfast.sizes(including: ServeSize(.wineGlass, 50))
        #expect(sizes.contains(bottle))
        #expect(DrinkCategory.fortified.serves.allSatisfy(sizes.contains))
        #expect(Set(sizes).count == sizes.count)
    }

    @Test func aDrinkTheCatalogueDoesntKnowKeepsItsTypesSizes() {
        let own = Drink(name: "Home brew", category: .fortified, abv: 15, vessel: .wineBottle, volumeMl: 750)
        #expect(own.sizes(including: ServeSize(.wineGlass, 50)) == DrinkCategory.fortified.serves)
        #expect(own.sizes(including: ServeSize(.wineBottle, 750)) == [ServeSize(.wineBottle, 750)] + DrinkCategory.fortified.serves)
    }
}

@Suite struct DayKeyTests {
    @Test func roundTripsThroughCivilDates() {
        #expect(DayKey(year: 1970, month: 1, day: 1).number == 0)
        for number in stride(from: -800_000, through: 800_000, by: 997) {
            let c = DayKey(number: number).components
            #expect(DayKey(year: c.year, month: c.month, day: c.day).number == number)
        }
        #expect(DayKey("2026-09-19")?.description == "2026-09-19")
    }

    @Test func refusesDatesThatDoNotExist() {
        #expect(DayKey("2026-9-3")?.description == "2026-09-03")
        #expect(DayKey("2024-02-29") != nil)
        for bad in ["2026-13-01", "2026-06-31", "2025-02-29", "30-09-2026", "0001-01-01", "999999999999999999-01-01", "2026-09"] {
            #expect(DayKey(bad) == nil, "\(bad)")
        }
    }

    @Test func knowsWeekdaysAndMonths() {
        #expect(DayKey(year: 2026, month: 9, day: 19).weekday == 7)
        #expect(DayKey(year: 2024, month: 2, day: 10).daysInMonth == 29)
        #expect(DayKey(year: 2026, month: 2, day: 10).daysInMonth == 28)
        #expect(DayKey(year: 2026, month: 9, day: 19).monthStart == DayKey(year: 2026, month: 9, day: 1))
    }
}

@Suite struct DayClockTests {
    @Test func smallHoursBelongToTheNightBefore() {
        #expect(clock.day(for: date(2026, 9, 20, 1, 30)) == DayKey(year: 2026, month: 9, day: 19))
        #expect(clock.day(for: date(2026, 9, 20, 5, 0)) == DayKey(year: 2026, month: 9, day: 20))
    }

    @Test func theRolloverHoldsOnTheNightsTheClocksChange() {
        // Back an hour on 25 October, forward on 29 March: 04:30 is still last night, 05:30 is already today.
        #expect(clock.day(for: date(2026, 10, 25, 4, 30)) == DayKey(year: 2026, month: 10, day: 24))
        #expect(clock.day(for: date(2026, 3, 29, 5, 30)) == DayKey(year: 2026, month: 3, day: 29))
        for day in [DayKey(year: 2026, month: 10, day: 25), DayKey(year: 2026, month: 3, day: 29)] {
            #expect(clock.day(for: clock.start(of: day)) == day)
            #expect(clock.day(for: clock.start(of: day).addingTimeInterval(-60)) == day - 1)
        }
    }

    @Test func resolvingATimeLandsWithinTheDrinkingDay() {
        let day = DayKey(year: 2026, month: 9, day: 19)
        #expect(clock.resolve(date(2000, 1, 1, 1, 30), into: day) == date(2026, 9, 20, 1, 30))
        #expect(clock.resolve(date(2000, 1, 1, 21, 0), into: day) == date(2026, 9, 19, 21, 0))
    }

    @Test func weeksStartOnTheCalendarsFirstWeekday() {
        #expect(clock.weekStart(of: DayKey(year: 2026, month: 9, day: 19)) == DayKey(year: 2026, month: 9, day: 14))
    }
}

@Suite struct LogbookTests {
    @Test func keepsDayTotalsInStepWithEntries() throws {
        var (logbook, drink) = try logbook()
        let night = date(2026, 9, 19, 21)
        logbook.log(Serve(drink), at: [night, night.addingTimeInterval(1800), date(2026, 9, 20, 1)])
        let saturday = DayKey(year: 2026, month: 9, day: 19)
        #expect(try ledger(logbook).totals(on: saturday).count == 3)

        let pours = try entries(logbook, saturday...saturday).map(\.pour)
        logbook.delete(pours[0])
        logbook.update(pours[1], time: date(2026, 9, 20, 20), vessel: .half, volumeMl: 284, price: 3)
        let after = try ledger(logbook)
        #expect(after.totals(on: saturday).count == 1)
        #expect(abs(after.totals(on: saturday + 1).units - Units.of(ml: 284, abv: 5)) < 0.0001)

        drink.abv = 4
        logbook.save(drink)
        #expect(abs(try ledger(logbook).totals(on: saturday).units - Units.of(ml: 568, abv: 4)) < 0.0001)
    }

    @Test func dryMarksGiveWayToDrinksAndEmptyDaysDisappear() throws {
        let (logbook, drink) = try logbook()
        let day = DayKey(year: 2026, month: 9, day: 10)
        logbook.setAlcoholFree(true, on: day)
        #expect(try ledger(logbook).status(on: day) == .alcoholFree)
        logbook.log(Serve(drink), at: [date(2026, 9, 10, 20)])
        #expect(try ledger(logbook).status(on: day) == .drank)
        try entries(logbook, day...day).forEach { logbook.delete($0.pour) }
        #expect(try logbook.writer.read { try Day.fetchCount($0) } == 0)
    }

    /// A guest ale logged as Beer at the pump clip's strength counts at that strength, and leaves Beer and its other
    /// entries as they were. Logging at the drink's own strength stores no override.
    @Test func aRoundLoggedAtItsOwnStrengthLeavesTheDrinkAlone() throws {
        let (logbook, drink) = try logbook()
        let day = DayKey(year: 2026, month: 9, day: 19)
        logbook.log(Serve(drink), at: [date(2026, 9, 19, 20)], abv: 5)
        logbook.log(Serve(drink), at: [date(2026, 9, 19, 21)], abv: 6.5)
        let logged = try entries(logbook, day...day).sorted { $0.timestamp < $1.timestamp }
        #expect(logged.map(\.pour.abvOverride) == [nil, 6.5])
        #expect(logged.map(\.abv) == [5, 6.5])
        #expect(abs(try ledger(logbook).totals(on: day).units - Units.of(ml: 568, abv: 5) - Units.of(ml: 568, abv: 6.5)) < 0.001)
        #expect(try logbook.writer.read { try Drink.fetchOne($0, key: drink.id)?.abv } == 5)

        let guest = logged[1].pour
        logbook.update(guest, time: guest.timestamp, vessel: .pint, volumeMl: 568, price: guest.price, abvOverride: 5.8)
        #expect(try entries(logbook, day...day).first { $0.id == guest.id }?.abv == 5.8)
        logbook.update(guest, time: guest.timestamp, vessel: .pint, volumeMl: 568, price: guest.price)
        #expect(try entries(logbook, day...day).allSatisfy { $0.abv == 5 })
        #expect(!Units.isStrength(0) && !Units.isStrength(101) && Units.isStrength(5.2))
    }

    /// Undo takes the drink logged last, not the one drunk last: one backdated from the long-press sheet is
    /// the one you meant to take back.
    @Test func undoTakesTheLastLoggedNotTheLastDrunk() throws {
        let (logbook, drink) = try logbook()
        let day = DayKey(year: 2026, month: 9, day: 19)
        logbook.log(Serve(drink), at: [date(2026, 9, 19, 22)])
        logbook.log(Serve(drink, .half, 284), at: [date(2026, 9, 19, 20)])
        logbook.undo(on: day)
        let left = try entries(logbook, day...day)
        #expect(left.count == 1 && left[0].vessel == .pint)
        #expect(try ledger(logbook).totals(on: day).count == 1)
        logbook.undo(on: day)
        logbook.undo(on: day)
        #expect(try ledger(logbook).status(on: day) != .drank)
    }

    /// A week with nights missing is a week of unknowns, not a light one.
    @Test func theWeeklyAverageLeavesOutDaysNobodyLogged() throws {
        let (logbook, drink) = try logbook()
        let monday = DayKey(year: 2026, month: 9, day: 14)
        logbook.log(Serve(drink), at: [date(2026, 9, 14, 20), date(2026, 9, 15, 20)])
        logbook.setAlcoholFree(true, on: monday + 2)
        let average = try #require(try ledger(logbook).weeklyAverage(over: monday...(monday + 6)))
        #expect(abs(average - Units.of(ml: 568, abv: 5) * 2 / 3 * 7) < 0.0001, "two pints over three logged days, at seven days a week")
        #expect(try ledger(logbook).weeklyAverage(over: (monday - 7)...(monday - 1)) == nil)
    }

    @Test func handSetSpendStandsUntilCleared() throws {
        let (logbook, drink) = try logbook()
        let day = DayKey(year: 2026, month: 9, day: 19)
        logbook.log(Serve(drink), at: [date(2026, 9, 19, 20), date(2026, 9, 19, 22)])
        #expect(try ledger(logbook).totals(on: day).cost == 10)

        logbook.setSpend(42, on: day)
        #expect(try ledger(logbook).totals(on: day).cost == 42)
        #expect(try ledger(logbook).derivedSpend(on: day) == 10)

        // Another round, and a rebuild, leave it standing.
        logbook.log(Serve(drink), at: [date(2026, 9, 19, 23)])
        logbook.rebuild()
        #expect(try ledger(logbook).totals(on: day).cost == 42)
        #expect(try ledger(logbook).derivedSpend(on: day) == 15)

        logbook.setSpend(nil, on: day)
        #expect(try ledger(logbook).spendOverride(on: day) == nil)
        #expect(try ledger(logbook).totals(on: day).cost == 15)
    }

    @Test func aSpendOnItsOwnIsntADrinkingDay() throws {
        let (logbook, _) = try logbook()
        let day = DayKey(year: 2026, month: 9, day: 1)
        logbook.setSpend(20, on: day)
        let after = try ledger(logbook)
        #expect(after.totals(on: day).cost == 20)
        #expect(!after.isLogged(day))
        logbook.setSpend(nil, on: day)
        #expect(try logbook.writer.read { try Day.fetchCount($0) } == 0)
    }

    @Test func rebuildAgreesWithIncrementalUpdates() throws {
        let (logbook, drink) = try logbook()
        for offset in 0..<20 {
            logbook.log(Serve(drink), at: [date(2026, 8, 1 + offset, 20), date(2026, 8, 1 + offset, 22)])
        }
        logbook.setAlcoholFree(true, on: DayKey(year: 2026, month: 8, day: 25))
        let incremental = try logbook.writer.read { try Day.order(Column("number")).fetchAll($0) }
        logbook.rebuild()
        #expect(try logbook.writer.read { try Day.order(Column("number")).fetchAll($0) } == incremental)
    }

    @Test func loggedDrinksHaveNoDeleteButCanBeHidden() throws {
        let (logbook, drink) = try logbook()
        logbook.log(Serve(drink), at: [.now])
        #expect(throws: (any Error).self) { try logbook.writer.write { _ = try drink.delete($0) } }
    }
}

@Suite struct TaperTests {
    let empty = Ledger(days: [], clock: clock)
    let weekly = Goal(isEnabled: true, taper: .proportional, baselineWeekly: 70, reductionPercent: 10, periodDays: 7, start: date(2026, 9, 1), targetWeekly: 14)

    @Test func scheduleCompoundsSmoothlyPerPeriod() throws {
        let start = DayKey(year: 2026, month: 9, day: 1)
        #expect(empty.dailyBudget(on: start, goal: weekly) == 10)
        #expect(abs(try #require(empty.dailyBudget(on: start + 7, goal: weekly)) - 9) < 0.0001)
        let midWeek = try #require(empty.dailyBudget(on: start + 3, goal: weekly))
        #expect(midWeek < 10 && midWeek > 9)
        #expect(empty.dailyBudget(on: start + 800, goal: weekly) == 2)
        #expect(empty.dailyBudget(on: start - 1, goal: weekly) == nil)
    }

    @Test func tenPercentADayIsExactlyTheSafeLimit() {
        var daily = weekly
        daily.periodDays = 1
        #expect(!daily.isFasterThanSafe)
        daily.reductionPercent = 25
        #expect(daily.isFasterThanSafe)
    }

    @Test func projectsTargetAndStopDates() throws {
        var goal = weekly
        // Started today by the drinking-day clock: before 5am `.now` is still yesterday's drinking day.
        goal.start = clock.start(of: empty.today)
        let projection = empty.projection(goal: goal)
        #expect((105...109).contains(empty.today.distance(to: try #require(projection.target))))
        // It starts at ten a day, which is already low enough to stop from, so the stop date is today
        // rather than months out at the tail of the curve.
        #expect(try #require(projection.stoppable) == empty.today)
    }
}

/// Offering the same cuts for every period would let "−50%" and "day" together mean halving drinking
/// daily, well past the rate the same screen warns is a withdrawal risk.
@Suite struct TaperOfferTests {
    /// The share is fixed at the fastest safe rate, so it stays within the limit however often it applies.
    /// A menu of shares could not promise that: −50% is safe once a week and −20% once every three days.
    @Test func nothingYouCanPickIsFasterThanIsSafe() {
        for period in Goal.periods {
            let goal = Goal(isEnabled: true, periodDays: period.days)
            #expect(!goal.isFasterThanSafe, "\(Int(Goal.standardCut))% every \(period.label) is \(goal.dailyCut) a day")
        }
    }

    @Test func thePeriodIsTheWholeOfThePace() {
        let paces = Goal.periods.map { Goal(periodDays: $0.days).dailyCut }
        #expect(paces == paces.sorted(by: >), "a day apart is the fastest, a week apart the gentlest")
        _ = Goal.pace(drinking: 20 * 7)
        #expect(abs(paces.first! - 0.10) < 0.0001)
        #expect(paces.last! < 0.02)
    }

    @Test func theDefaultIsTenPercentEveryFourDaysToNothing() {
        let goal = Goal()
        #expect(goal.reductionPercent == 10 && goal.periodDays == 4)
        #expect(goal.targetWeekly == 0)
        // The rate to start somebody on, slower than the fastest safe one.
        #expect(abs(goal.dailyCut - 0.026) < 0.001)
        #expect(!goal.isFasterThanSafe)
        let projection = Ledger(days: [], clock: clock).projection(goal: Goal(isEnabled: true, taper: .proportional, baselineWeekly: 70, start: clock.start(of: clock.today)))
        #expect(projection.target == nil, "a share never reaches nothing")
        #expect(projection.stoppable != nil, "and it always reaches a level it can be stopped from")
    }

    /// A goal saved when the picker offered other periods keeps its pace, not its number of days.
    @Test func aRetiredPeriodMovesToWhicheverKeepsThePace() throws {
        // -50% a week was 9.4% a day, which is nearest to 10% every day.
        let brisk = #"{"isEnabled":true,"reductionPercent":50,"periodDays":7}"#
        let moved = try JSONDecoder().decode(Goal.self, from: Data(brisk.utf8))
        #expect(moved.reductionPercent == Goal.standardCut)
        #expect(moved.periodDays == 1, "9.4% a day belongs next to 10% a day, not next to a week")
        // -10% every twelve weeks was 0.1% a day, which is nearest to the gentlest still offered.
        let gentle = #"{"isEnabled":true,"reductionPercent":10,"periodDays":84}"#
        #expect(try JSONDecoder().decode(Goal.self, from: Data(gentle.utf8)).periodDays == 7)
    }

    /// The numbers the screen leans on, tied to where they come from. DHSC's UK clinical guidelines for
    /// alcohol treatment (ch. 8, Nov 2025) for the pace; NICE CG115 recs 1.3.4.1 and 1.3.4.5 for when
    /// to refer to a clinician instead of offering a slower plan.
    @Test func theLimitsAreTheOnesTheGuidanceGives() {
        #expect(Goal.safeDailyCut == 0.10, "DHSC: no more than 10% a day")
        #expect(Goal.slowerAboveWeekly / 7 == 25, "DHSC: over 25 a day, consider 10% every four days")
        #expect(Goal.assistedWithdrawalWeekly / 7 == 15, "NICE CG115 1.3.4.1")
        #expect(Goal.inpatientWeekly / 7 == 30, "NICE CG115 1.3.4.5")
        // The default is what DHSC suggests for the people this app mostly serves.
        #expect(Goal().periodDays == 4 && Goal().reductionPercent == 10)
    }

    /// A share is self-limiting: ten per cent of whatever is being drunk cannot breach the ceiling in any
    /// period. A fixed number of units can, near the bottom of the taper.
    @Test func nothingOfferedStartsSteeperThanTheCeiling() {
        for daily in stride(from: 4.0, through: 80, by: 2) {
            let weekly = daily * 7
            for period in Goal.periods(from: weekly) {
                let share = Goal(periodDays: period.days)
                #expect(!share.isFasterThanSafe)
                for units in Goal.unitCuts(from: weekly, perDays: period.days) {
                    let opening = units / Double(period.days) / daily
                    // The smallest cut always stands, even where a tenth of the drinking is less than it.
                    guard units > Goal.unitCuts.min()!, weekly >= Goal.assistedWithdrawalWeekly else { continue }
                    #expect(opening <= Goal.safeDailyCut + 0.0001,
                            "−\(units) u every \(period.label) on \(daily) u/day opens at \(opening)")
                }
            }
        }
    }

    @Test func aFastTaperIsWithheldFromWhoeverIsDrinkingMost() {
        // DHSC names 25 a day as the point to go slower, and says every four days rather than every day.
        #expect(Goal.periods(from: 14 * 7).map(\.days) == [1, 3, 4, 7])
        #expect(Goal.periods(from: 20 * 7).map(\.days) == [3, 4, 7], "ours, on NICE's line at 15")
        #expect(Goal.periods(from: 40 * 7).map(\.days) == [4, 7])
    }

    /// Ten per cent is the only rate the guidance gives, so it is the only one enforced. A share is
    /// self-limiting and a fixed number of units is not, so only the linear amounts are filtered.
    @Test func noLinearAmountOpensSteeperThanTenPerCent() {
        for daily in stride(from: 4.0, through: 80, by: 1) {
            for period in Goal.periods(from: daily * 7) {
                let offered = Goal.unitCuts(from: daily * 7, perDays: period.days)
                for units in offered where units > Goal.unitCuts[0] {
                    let opening = units / Double(period.days) / daily
                    #expect(opening <= Goal.safeDailyCut + 0.0001,
                            "−\(units) u every \(period.label) on \(daily) u/day opens at \(opening)")
                }
            }
        }
    }

    /// Dynamic is a plan and does not read the log: the pace follows where the budget has got to, so it
    /// quickens a rung at a time on the way down and nothing drunk moves it.
    @Test func dynamicQuickensAsTheBudgetFalls() throws {
        let goal = Goal(isEnabled: true, taper: .dynamic, baselineWeekly: 40 * 7, start: date(2026, 9, 1))
        let ledger = Ledger(days: [], clock: clock)
        let start = DayKey(year: 2026, month: 9, day: 1)
        let day = { try #require(ledger.dailyBudget(on: start + $0, goal: goal)) }
        // It opens on the rung the guidance names for over 25 a day.
        let first = try day(0) - day(1)
        #expect(abs(first / 40 - Goal.rate(forPace: 4)) < 0.0001)
        // And by the time the budget is under fifteen it's on the quickest.
        let at60 = try day(60)
        let late = try at60 - day(61)
        #expect(abs(late / at60 - Goal.rate(forPace: 1)) < 0.0001)
        // Falling all the way, and never faster than the ceiling.
        let (top, middle, bottom) = (try day(0), try day(30), try day(60))
        #expect(bottom < middle && middle < top)
        let steps = try (0..<90).map { try (day($0) - day($0 + 1)) / day($0) }
        #expect(steps.allSatisfy { $0 <= Goal.safeDailyCut + 0.0001 })
        #expect(steps.first! < steps.last!, "gentle at the top, quick at the bottom")
    }

    /// The ladder and the picker are the same list, so the automatic pace can never be gentler than
    /// the quickest you could have picked by hand at that level.
    @Test func theLadderIsWhateverThePickerWouldOffer() {
        for daily in stride(from: 4.0, through: 80, by: 1) {
            let quickest = Goal.periods(from: daily * 7).map(\.days).min()
            #expect(Goal.pace(drinking: daily * 7) == quickest, "at \(daily) u/day")
        }
        #expect(Goal.pace(drinking: 40 * 7) == 4, "the DHSC limit over 25 a day")
        #expect(Goal.pace(drinking: 20 * 7) == 3, "ours, on NICE's line at 15")
        #expect(Goal.pace(drinking: 14 * 7) == 1, "the ceiling, under it")
    }

    /// A stepped taper's own period is never used, so anything that names its pace has to ask the ladder.
    @Test func aSteppedTapersPaceIsTheRungItHasReached() throws {
        let goal = Goal(isEnabled: true, taper: .dynamic, baselineWeekly: 40 * 7, periodDays: 7, start: date(2026, 9, 1))
        let ledger = Ledger(days: [], clock: clock)
        let start = DayKey(year: 2026, month: 9, day: 1)
        #expect(ledger.pace(on: start - 5, goal: goal) == 4, "before it starts, its baseline's rung")
        #expect(ledger.pace(on: start, goal: goal) == 4)
        #expect(ledger.pace(on: start + 90, goal: goal) == 1)
        var fixed = goal
        fixed.taper = .proportional
        #expect(ledger.pace(on: start + 90, goal: fixed) == 7, "any other taper is the period it was given")
    }

    @Test func theExportDescribesTheSteppedTaperItRuns() throws {
        var settings = Exporter.Settings()
        settings.goal = Goal(isEnabled: true, taper: .dynamic)
        let (logbook, _) = try logbook()
        let text = Exporter.markdown(try logbook.writer.read { try Exporter.backup($0, settings: settings) })
        #expect(text.contains("stepped taper") && text.contains("fixed schedule"))
        #expect(!text.contains("average"), "it reads nothing of what's drunk")
    }

    /// Nothing logged changes the budget.
    @Test func dynamicIgnoresWhatIsActuallyDrunk() throws {
        let goal = Goal(isEnabled: true, taper: .dynamic, baselineWeekly: 30 * 7, start: date(2026, 9, 1))
        let start = DayKey(year: 2026, month: 9, day: 1)
        let quiet = (0..<7).map { Day(number: (start + $0).number, isAlcoholFree: true) }
        let empty = Ledger(days: [], clock: clock), logged = Ledger(days: quiet, clock: clock)
        let withoutLog = try #require(empty.dailyBudget(on: start + 10, goal: goal))
        let withLog = try #require(logged.dailyBudget(on: start + 10, goal: goal))
        #expect(withoutLog == withLog)
    }

    /// Raising a taper's starting point can remove its pace from the offered list. It then steps to the
    /// quickest pace still offered rather than to the gentlest.
    @Test func raisingTheStartMovesToTheNextPaceStillOffered() {
        // Every day is offered at 14 a day. At 20 it is not, and three days is the next one along.
        #expect(Goal.nearestOffered(period: 1, from: 14 * 7) == 1)
        #expect(Goal.nearestOffered(period: 1, from: 20 * 7) == 3)
        // Past 25 the guidance removes the quicker two, so four days is what remains.
        #expect(Goal.nearestOffered(period: 1, from: 30 * 7) == 4)
        #expect(Goal.nearestOffered(period: 3, from: 30 * 7) == 4)
        // A pace that's still offered is left where it is.
        #expect(Goal.nearestOffered(period: 4, from: 80 * 7) == 4)
    }

    @Test func raisingTheStartKeepsALinearCutIfItCan() {
        // Two a day is safe from forty. From eighteen it is over a tenth, so it drops to one and a half.
        #expect(Goal.nearestOffered(units: 2, from: 40 * 7, perDays: 1) == 2)
        #expect(Goal.nearestOffered(units: 2, from: 18 * 7, perDays: 1) == 1.5)
        // At ten a day it is a fifth, so it drops again.
        #expect(Goal.nearestOffered(units: 2, from: 10 * 7, perDays: 1) == 1)
        // Spread over four days the same two units is gentle again.
        #expect(Goal.nearestOffered(units: 2, from: 18 * 7, perDays: 4) == 2)
    }

    @Test func theOpeningStepIsWhatThePercentageHides() {
        #expect(abs(Goal(taper: .proportional, periodDays: 1).openingDrop(from: 60 * 7) - 6) < 0.0001, "a tenth of sixty")
        // Dynamic's is whatever rung sixty a day puts it on, which is the gentlest.
        #expect(abs(Goal(taper: .dynamic).openingDrop(from: 60 * 7) - 60 * Goal.rate(forPace: 4)) < 0.0001)
        #expect(abs(Goal(taper: .linear, reductionUnits: 2, periodDays: 4).openingDrop(from: 60 * 7) - 0.5) < 0.0001)
    }

    /// Ten per cent of whatever the taper starts from, wherever that is.
    @Test func aLinearCutIsWithheldWhereverItWouldOpenTooSteep() {
        // Two a day off twenty a day is a tenth of it, right on the ceiling; off eighteen it's over.
        #expect(Goal.unitCuts(from: 18 * 7, perDays: 1) == [0.5, 1.0, 1.5])
        #expect(Goal.unitCuts(from: 40 * 7, perDays: 1) == Goal.unitCuts)
        // Ten a day would be a fifth gone by morning, so only a tenth of it stands.
        #expect(Goal.unitCuts(from: 10 * 7, perDays: 1) == [0.5, 1.0])
        #expect(Goal.unitCuts(from: 15 * 7, perDays: 1) == [0.5, 1.0, 1.5])
        // However little is being drunk, the smallest stands rather than leaving nothing.
        #expect(Goal.unitCuts(from: 2 * 7, perDays: 1) == [0.5])
        // Spread over four days the same two units is gentle again, so it comes back either way.
        #expect(Goal.unitCuts(from: 18 * 7, perDays: 4) == Goal.unitCuts)
    }

    @Test func aLinearCutStopsAtTwoUnits() {
        #expect(Goal.unitCuts.max() == 2)
        #expect(Goal.unitCuts.contains(0.5) && Goal.unitCuts.contains(1))
        var goal = Goal(taper: .linear, reductionUnits: 5)
        goal.reductionUnits = 5
        #expect(goal.reductionUnits == 5, "the model holds what it's given")
    }
}

/// A linear taper takes the same units off every day rather than the same share, so unlike a proportional
/// one it reaches nothing, and takes a bigger share the lower it gets.
@Suite struct LinearTaperTests {
    private let start = DayKey(year: 2026, month: 9, day: 1)
    private var goal: Goal {
        Goal(isEnabled: true, taper: .linear, baselineWeekly: 70, reductionUnits: 1, periodDays: 7,
             start: date(2026, 9, 1), targetWeekly: 0)
    }

    @Test func comesDownByTheSameAmountEveryDay() throws {
        let ledger = Ledger(days: [], clock: clock)
        // 70 a week is 10 a day; 1 u/day off per week is a seventh of a unit a day.
        let day = { try #require(ledger.dailyBudget(on: self.start + $0, goal: self.goal)) }
        #expect(abs(try day(0) - 10) < 0.0001)
        #expect(abs(try day(7) - 9) < 0.0001)
        #expect(abs(try day(70) - 0) < 0.0001)
        let steps = try (0..<30).map { try day($0 + 1) - day($0) }
        #expect(steps.allSatisfy { abs($0 - steps[0]) < 0.0001 }, "\(steps.prefix(5))")
    }

    @Test func landsOnNothingAndStaysThere() throws {
        let ledger = Ledger(days: [], clock: clock)
        #expect(try #require(ledger.dailyBudget(on: start + 140, goal: goal)) == 0)
    }

    /// The proportional taper only approaches nought; the linear one reaches it.
    @Test func hasAdateForNothingWhereProportionalNeverDoes() {
        let today = clock.today
        let landing = Goal(isEnabled: true, taper: .linear, baselineWeekly: 70, reductionUnits: 1,
                           periodDays: 7, start: clock.start(of: today), targetWeekly: 0)
        let easing = Goal(isEnabled: true, taper: .proportional, baselineWeekly: 70,
                          periodDays: 7, start: clock.start(of: today), targetWeekly: 0)
        let ledger = Ledger(days: [], clock: clock)
        #expect(ledger.projection(goal: landing).target != nil)
        #expect(ledger.projection(goal: easing).target == nil)
    }

    /// Its share of what's left climbs as the budget falls, which is the risk a proportional taper doesn't carry.
    @Test func saysWhereItStartsCuttingFasterThanIsSafe() {
        // A seventh of a unit a day is 10% of 1.43 u/day, and sharper than that below it.
        #expect(abs(goal.sharpensBelow - (1.0 / 7) / Goal.safeDailyCut) < 0.0001)
        #expect(!goal.isFasterThanSafe)
    }

    /// The 10%-a-day limit is about withdrawal, which is not a risk near the guideline. Saying a taper turns
    /// sharp below 1.4 u/day would warn about the level the same screen recommends.
    @Test func saysNothingWhereTheGuidelineWouldContradictIt() {
        #expect(goal.sharpensBelow < Units.weeklyGuideline / 7)
        #expect(!goal.sharpensWhileItMatters(from: 40 * 7))
        // A unit a day off every day sharpens from ten a day down, which is worth knowing about.
        var brisk = goal
        brisk.periodDays = 1
        #expect(brisk.sharpensBelow == 10)
        #expect(brisk.sharpensWhileItMatters(from: 40 * 7))
        #expect(!brisk.sharpensWhileItMatters(from: 10 * 7), "nothing to warn about at ten a day")
        // Nothing to say about a taper that isn't linear, whatever its numbers.
        var easing = brisk
        easing.taper = .proportional
        #expect(!easing.sharpensWhileItMatters(from: 40 * 7))
    }
}

/// A share that offers a type the receiver cannot read falls back to the auto-registered file URL: a
/// 170-byte path into this app's sandbox, useless outside it.
@Suite struct ExportTypeTests {
    @Test func markdownIsOfferedAsMarkdownNotJustAsAFileNamedMd() throws {
        let markdown = try #require(UTType("net.daringfireball.markdown"))
        #expect(markdown.preferredFilenameExtension == "md")
        // What the file is written as has to be what it's offered as, or the two disagree.
        #expect(markdown.conforms(to: .plainText), "a receiver asking for text should still match")
    }

    @Test func theExportIsWorthSharing() throws {
        let (logbook, drink) = try logbook()
        logbook.log(Serve(drink), at: [.now])
        let backup = try logbook.writer.read { try Exporter.backup($0, settings: .init()) }
        let text = Exporter.markdown(backup)
        #expect(text.count > 170, "the bug shipped 170 bytes of file path instead of this")
        #expect(text.contains(drink.name))
    }
}

/// `Prefs` reads the goal with `try?` and falls back to a fresh one, so a goal that won't decode is a
/// goal silently thrown away. Every field has to be optional on the way in.
@Suite struct GoalDecodingTests {
    @Test func aGoalSavedBeforeAFieldExistedKeepsWhatItDidSet() throws {
        let old = #"{"isEnabled":true,"isDynamic":false,"baselineWeekly":70,"reductionPercent":25,"periodDays":7,"targetWeekly":14}"#
        let goal = try JSONDecoder().decode(Goal.self, from: Data(old.utf8))
        #expect(goal.isEnabled && goal.baselineWeekly == 70 && goal.targetWeekly == 14)
        #expect(goal.taper == .proportional, "isDynamic:false was the proportional taper")
        #expect(goal.reductionUnits == Goal().reductionUnits, "a field it never knew about takes the default")
        // 25% a week was 4% a day, and the nearest pace still offered is 10% every three days.
        #expect(goal.reductionPercent == Goal.standardCut && goal.periodDays == 3)
        #expect(abs(goal.dailyCut - 0.0345) < 0.001, "and it's still going at roughly the pace it was")
    }

    @Test func theOldDynamicFlagBecomesTheDynamicTaper() throws {
        let old = #"{"isEnabled":true,"isDynamic":true}"#
        #expect(try JSONDecoder().decode(Goal.self, from: Data(old.utf8)).taper == .dynamic)
    }

    @Test func aGoalSurvivesTheRoundTrip() throws {
        let goal = Goal(isEnabled: true, taper: .linear, baselineWeekly: 63, reductionUnits: 2, periodDays: 7)
        #expect(try JSONDecoder().decode(Goal.self, from: JSONEncoder().encode(goal)) == goal)
    }
}

/// A budget taken from a rolling average of what was drunk would vanish across a gap in the log, and a
/// quiet day could take three quarters off it. Dynamic is a plan that reads nothing from the log.
@Suite struct DynamicBudgetTests {
    @Test func aGapInTheLogNoLongerLeavesYouWithoutABudget() throws {
        let (logbook, _) = try logbook()
        let goal = Goal(isEnabled: true, taper: .dynamic, baselineWeekly: 70, start: clock.start(of: clock.today))
        #expect(try ledger(logbook).dailyBudget(on: clock.today, goal: goal) != nil)
    }
}

@Suite struct CurveTests {
    @Test func cumulativeStepsUpAtEachDrink() {
        let day = DayKey(year: 2026, month: 9, day: 19)
        let drink = beer()
        let entries = [date(2026, 9, 19, 20), date(2026, 9, 20, 1)].map {
            Entry(pour: Pour(drinkId: drink.id, timestamp: $0, day: day.number, vessel: .pint, volumeMl: 568, price: 5), drink: drink)
        }
        let points = Ledger(days: [], clock: clock).cumulative(entries, on: day)
        #expect(points.map(\.x) == [0, 15, 20, 24])
        #expect(abs(points.last!.units - 2 * Units.of(ml: 568, abv: 5)) < 0.001)
    }

    /// The week line is smoothed only lightly, which must not cost it the two things that make it a
    /// running total: it only ever rises, and it ends on the week's mean.
    @Test func theWeekAverageIsSmoothedButStillARunningTotal() {
        let day = DayKey(year: 2026, month: 9, day: 20)
        let week = (day - 7)...(day - 1)
        let drink = beer()
        // A pint on two of the seven days, hours apart, so an unsmoothed mean would step twice. The other
        // five are alcohol-free, so all seven count and the mean lands on two pints across seven days.
        let drinking = [DayKey(year: 2026, month: 9, day: 14), DayKey(year: 2026, month: 9, day: 18)]
        let entries = zip(drinking, [date(2026, 9, 14, 19), date(2026, 9, 18, 22)]).map { when, at in
            Entry(pour: Pour(drinkId: drink.id, timestamp: at, day: when.number, vessel: .pint, volumeMl: 568, price: 5), drink: drink)
        }
        let wet = Set(drinking.map(\.number))
        let rows = week.map { Day(number: $0.number, isAlcoholFree: !wet.contains($0.number), count: wet.contains($0.number) ? 1 : 0) }
        let points = Ledger(days: rows, clock: clock).averageCumulative(entries, over: week)
        #expect(!points.isEmpty)
        #expect(zip(points, points.dropFirst()).allSatisfy { $0.units <= $1.units + 0.000_1 })
        #expect(abs(points.last!.units - 2 * Units.of(ml: 568, abv: 5) / 7) < 0.001)
        #expect(points.first!.units == 0)
    }
}

@Suite struct ReferenceTests {
    @Test func entriesFollowTheirDrinkButKeepTheirSizeAndPrice() throws {
        var (logbook, drink) = try logbook(drink: Drink(name: "Staropramen", category: .beer, abv: 5, vessel: .can, volumeMl: 440, price: 2))
        logbook.log(Serve(drink), at: [.now])
        logbook.log(Serve(drink, .pint, 568), at: [.now])
        drink.name = "Staropramen Premium"
        drink.abv = 4
        drink.price = 3
        logbook.save(drink)
        let today = clock.day(for: .now)
        let logged = try entries(logbook, today...today)
        #expect(logged.allSatisfy { $0.name == "Staropramen Premium" && $0.abv == 4 })
        #expect(logged.map(\.vessel) == [.can, .pint])
        #expect(logged[0].price == 2)
        // The can was priced by hand at £2 and keeps it. The pint was never priced by hand, so it took
        // the catalogue's pint price rather than £2 stretched to a pint's worth of volume.
        #expect(abs(logged[1].price - Catalog.price(name: "Staropramen", category: .beer, vessel: .pint, ml: 568)!) < 0.0001)
    }
}

@MainActor @Suite struct BackupTests {
    private func prefs() -> Prefs { Prefs(store: UserDefaults(suiteName: "test-\(UUID())")!) }

    @Test func roundTripsAndIsIdempotent() throws {
        let prefs = prefs()
        let source = try AppDatabase.inMemory()
        let logbook = Logbook(writer: source.writer, clock: prefs.clock)
        let drink = Drink(name: "Hepcat", category: .beer, abv: 4.6, vessel: .pint, volumeMl: 568)
        logbook.add(drink)
        logbook.pin(Serve(drink, .can, 440, price: 3))
        logbook.log(Serve(drink), at: [.now.addingTimeInterval(-3600 * 30)], abv: 5.2)
        logbook.setAlcoholFree(true, on: prefs.clock.today - 3)
        let settings = Exporter.Settings(prefs)
        let data = Exporter.json(try source.reader.read { try Exporter.backup($0, settings: settings) })

        let target = try AppDatabase.inMemory()
        #expect(try Exporter.restore(data, writer: target.writer, prefs: prefs) == 1)
        #expect(try Exporter.restore(data, writer: target.writer, prefs: prefs) == 0)
        try target.reader.read { db in
            #expect(try Pour.fetchCount(db) == 1)
            #expect(try Pour.fetchOne(db)?.abvOverride == 5.2)
            let days = try Day.fetchAll(db)
            #expect(days.count == 2 && days.filter(\.isAlcoholFree).count == 1)
            #expect(try Favourite.fetchCount(db) == 2)
            #expect(try Favourite.filter(Column("vessel") == "can").fetchOne(db)?.price == 3)
        }
    }

    @Test func restoringOntoAFreshInstallDoesntDoubleDrinks() throws {
        let prefs = prefs()
        let source = try AppDatabase.inMemory()
        let logbook = Logbook(writer: source.writer, clock: prefs.clock)
        let beer = try #require(Generics.drinks([]).first { $0.name == "Beer" })
        logbook.log(Serve(beer), at: [.now])
        let settings = Exporter.Settings(prefs)
        let data = Exporter.json(try source.reader.read { try Exporter.backup($0, settings: settings) })

        let (drinks, favourites) = try source.reader.read { (try Drink.fetchCount($0), try Favourite.fetchCount($0)) }

        let fresh = try AppDatabase.inMemory()
        // A day before the backup's, since a restore leaves alone a day that already has drinks.
        Logbook(writer: fresh.writer, clock: prefs.clock).log(Serve(beer), at: [.now.addingTimeInterval(-2 * 86400)])
        try Exporter.restore(data, writer: fresh.writer, prefs: prefs)
        let restored = try fresh.reader.read { db in
            (try Drink.fetchCount(db), try Favourite.fetchCount(db), try Pour.including(required: Pour.drink).fetchCount(db))
        }
        #expect(restored.0 == drinks && restored.1 == favourites && restored.2 == 2)
    }

    @Test func importingADryDayKeepsASpendSetByHand() throws {
        let prefs = prefs()
        let database = try AppDatabase.inMemory()
        let day = DayKey(year: 2026, month: 9, day: 11)
        Logbook(writer: database.writer, clock: prefs.clock).setSpend(12, on: day)
        let json = #"{"days": [{"date": "2026-09-11", "status": "alcohol_free"}]}"#
        try Exporter.restore(Data(json.utf8), writer: database.writer, prefs: prefs)
        let row = try #require(try database.reader.read { try Day.fetchOne($0, key: day.number) })
        #expect(row.isAlcoholFree && row.costOverride == 12)
    }

    @Test func importsDailyTotalsFromAnotherApp() throws {
        let prefs = prefs()
        let database = try AppDatabase.inMemory()
        let json = """
        {"days": [
            {"date": "2026-09-12", "status": "drank", "units": 30.6, "kcal": 2696, "cost": 42.0},
            {"date": "2026-09-11", "status": "alcohol_free"}
        ]}
        """
        #expect(try Exporter.restore(Data(json.utf8), writer: database.writer, prefs: prefs) == 1)
        let ledger = Ledger(days: try database.reader.read { try Day.fetchAll($0) }, clock: prefs.clock)
        let saturday = DayKey(year: 2026, month: 9, day: 12)
        #expect(abs(ledger.totals(on: saturday).units - 30.6) < 0.001)
        #expect(ledger.totals(on: saturday).kcal == 2696)
        #expect(ledger.status(on: saturday - 1) == .alcoholFree)
    }
}

/// The table, its prices and the lookups are the shared core's, and its own tests hold them to what they were. These
/// check that this app maps what it gives onto its own types without dropping anything.
@Suite struct CatalogTests {
    @Test func everyBrandAndItemIsMapped() {
        #expect(Catalog.brands.count == catalogBrands().count)
        #expect(Catalog.items.count == catalogItems().count)
        #expect(Catalog.brands.allSatisfy { !$0.sizes.isEmpty })
    }

    /// The mappings are exhaustive switches, so only a case mapped onto the wrong one can slip through.
    @Test func theCoresKindsAreTheAppsKinds() {
        for category in DrinkCategory.allCases {
            #expect(DrinkCategory(category.kind) == category)
        }
        for vessel in Vessel.allCases {
            #expect(Vessel(vessel.kind) == vessel)
        }
        let labels = catalogCategoryLabels()
        #expect(labels.count == DrinkCategory.allCases.count)
        for label in labels {
            #expect(DrinkCategory(label.category).label == label.label, "\(label.category)")
        }
    }

    @Test func searchFindsBrandsAndKinds() {
        #expect(Catalog.search("stella").contains { $0.name == "Stella Artois" })
        #expect(Catalog.search("Red wine").allSatisfy { $0.category == .redWine })
        #expect(Catalog.search("  ").isEmpty)
        #expect(Catalog.search("lowenbrau").contains { $0.name == "Löwenbräu Original" })
    }

    @Test func theGenericsAreOfferedInTheirCommonSizesWithNothingStored() throws {
        let tiles = Generics.serves([])
        #expect(tiles.filter { $0.drink.name == "Beer" }.map(\.volumeMl) == [568, 284, 440, 500, 330, 500, 660])
        #expect(tiles.filter { $0.drink.name == "Red wine" }.map(\.volumeMl) == [175, 250, 750])
        #expect(tiles.last?.drink.category == .units)
        let database = try AppDatabase.inMemory()
        #expect(try database.reader.read { try Serve.grid($0) }.first?.drink.name == "Beer")
    }

    @Test func aGenericIsStoredUnderItsFixedIdWhenFirstLogged() throws {
        let database = try AppDatabase.inMemory()
        let logbook = Logbook(writer: database.writer, clock: clock)
        let beer = try #require(Generics.drinks([]).first)
        #expect(try database.reader.read { try Drink.fetchCount($0) } == 0)
        logbook.log(Serve(beer, .half, 284), at: [.now])
        logbook.log(Serve(beer), at: [.now])
        let stored = try database.reader.read { try Drink.fetchAll($0) }
        #expect(stored.map(\.id) == [beer.id])
        #expect(Generics.drinks(stored).first == stored.first)
    }

    @Test func aStoredGenericTakesThePlaceOfItsKindAndHidingItHidesTheTiles() throws {
        var mine = Drink(name: "Lager", category: .beer, abv: 4.2, vessel: .pint, volumeMl: 568, isGeneric: true)
        #expect(Generics.drinks([mine]).first == mine)
        mine.isHidden = true
        #expect(!Generics.serves([mine]).contains { $0.drink.category == .beer })
        #expect(Generics.drinks([mine], includingHidden: true).first == mine)
    }
}

/// The `pour` table is the only one that grows without bound, a row per drink. Every other table holds a few
/// hundred rows at most, where a scan costs nothing and an index would only slow writes. This checks that the two
/// indexes that matter exist and that SQLite uses them.
@Suite struct IndexTests {
    private func database() throws -> AppDatabase { try AppDatabase.inMemory() }

    @Test func pourIsIndexedOnTheColumnsItIsQueriedBy() throws {
        let indexed = try database().writer.read { db in
            try db.indexes(on: "pour").flatMap(\.columns)
        }
        #expect(indexed.contains("day"))
        #expect(indexed.contains("drinkId"))
    }

    @Test func theDayRangeAndTheDrinkLookupBothUseAnIndex() throws {
        let plans = try database().writer.read { db -> [String] in
            try [Row.fetchAll(db, sql: "EXPLAIN QUERY PLAN SELECT * FROM pour WHERE day BETWEEN 1 AND 7"),
                 Row.fetchAll(db, sql: "EXPLAIN QUERY PLAN SELECT COUNT(*) FROM pour WHERE drinkId = x'00'")]
                .map { $0.map { $0["detail"] as String? ?? "" }.joined(separator: " ") }
        }
        // "USING COVERING INDEX" also counts: it is a better plan on the same index.
        #expect(plans.allSatisfy { $0.contains("SEARCH pour USING") }, "\(plans)")
        #expect(!plans.contains { $0.contains("SCAN pour") }, "\(plans)")
    }

    @Test func entriesComeBackInIndexOrderWithoutASort() throws {
        // The same request `EntriesRequest` makes.
        let plan = try database().writer.read { db in
            let sql = try Pour
                .filter((1...7).contains(Column("day")))
                .including(required: Pour.drink)
                .order(Column("day"), Column("timestamp"))
                .makePreparedRequest(db).statement.sql
            return try Row.fetchAll(db, sql: "EXPLAIN QUERY PLAN " + sql, arguments: [1, 7]).map { $0["detail"] as String? ?? "" }.joined(separator: " ")
        }
        #expect(plan.contains("pour_on_day_timestamp"), "\(plan)")
        #expect(!plan.contains("TEMP B-TREE"), "\(plan)")
    }
}

@Suite struct BudgetTextTests {
    @Test func overReadsAsHowFarOverNotANegativeLeft() {
        #expect(2.0.leftText(of: 4.5) == "2.5 of 4.5 left")
        #expect(5.8.leftText(of: 4.5) == "1.3 over 4.5")
        #expect(4.5.leftText(of: 4.5) == "0.0 of 4.5 left")
    }
}

@Suite struct KeypadTests {
    private func typed(_ keys: String..., over value: Double = 0, as quantity: Quantity) -> KeypadEntry {
        var entry = KeypadEntry(value, as: quantity)
        for key in keys { entry.press(key, as: quantity) }
        return entry
    }

    @Test func digitsFillFromTheSmallestPlaceUp() {
        #expect(typed("4", "6", as: .strength).value(as: .strength) == 4.6)
        #expect(typed("1", "5", "0", as: .money("GBP")).value(as: .money("GBP")) == 1.5)
        #expect(typed("6", "00", as: .money("GBP")).value(as: .money("GBP")) == 6)
        #expect(typed("1", "5", "0", as: .money("JPY")).value(as: .money("JPY")) == 150)
        #expect(typed("4", "4", "0", as: .millilitres).value(as: .millilitres) == 440)
    }

    @Test func theFirstDigitReplacesTheFigureItOpenedOn() {
        #expect(typed("5", "2", over: 4.6, as: .strength).value(as: .strength) == 5.2)
    }

    /// A strength held to two places must survive being looked at.
    @Test func anUntouchedFigureIsNotRounded() {
        #expect(KeypadEntry(4.25, as: .strength).value(as: .strength) == 4.25)
    }

    @Test func deleteTakesTheLastDigitOff() {
        var entry = KeypadEntry(6.9, as: .money("GBP"))
        entry.delete()
        #expect(entry.value(as: .money("GBP")) == 0.69)
        entry.press("5", as: .money("GBP"))
        #expect(entry.value(as: .money("GBP")) == 6.95)
    }

    @Test func aDigitPastTheMaximumIsIgnored() {
        #expect(typed("1", "0", "0", "0", as: .strength).value(as: .strength) == 100)
        #expect(typed("1", "0", "0", "1", as: .strength).value(as: .strength) == 10)
        #expect(typed("5", "6", "9", as: .units(max: 56.8)).value(as: .units(max: 56.8)) == 5.6)
    }

    @Test func onlySomeFiguresCanBeNothing() {
        #expect(!KeypadEntry(0, as: .strength).isValid(as: .strength))
        #expect(!KeypadEntry(0, as: .units()).isValid(as: .units()))
        #expect(KeypadEntry(0, as: .money("GBP")).isValid(as: .money("GBP")))
        #expect(KeypadEntry(0, as: .dailyUnits(canBeZero: true)).isValid(as: .dailyUnits(canBeZero: true)))
    }
}
