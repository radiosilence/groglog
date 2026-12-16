import Foundation
import GRDB
import GrogLogCore
import GRDBQuery
import WidgetKit
import os

/// Every change to the log goes through here, each as one transaction. After a change only the affected days'
/// totals are recomputed from their entries, so `Day` rows are always derived, never incremented, and cannot drift.
/// Observed queries refresh as each transaction commits.
nonisolated struct Logbook: Sendable {
    let writer: any DatabaseWriter
    let clock: DayClock
    /// Whether changed days are copied into Health afterwards. Off for demo data and tests so sample drinks are
    /// never written into the user's health record.
    var mirrorsToHealth = false

    // MARK: Entries

    /// `abv` logs these at a strength of their own, leaving the drink as it is.
    func log(_ serve: Serve, at times: [Date], abv: Double? = nil) {
        defer { mirror(Set(times.map { clock.day(for: $0) })) }
        let abvOverride = logbookAbvOverride(drinkAbv: serve.drink.abv, abv: abv)
        write { db in
            try store(serve.drink, db)
            for time in times {
                try Pour(drinkId: serve.drink.id, timestamp: time, day: clock.day(for: time).number, vessel: serve.vessel, volumeMl: serve.volumeMl, price: serve.price, abvOverride: abvOverride).insert(db)
            }
            if let latest = times.max() {
                try Favourite
                    .filter(Column("drinkId") == serve.drink.id && Column("vessel") == serve.vessel.rawValue && Column("volumeMl") == serve.volumeMl)
                    .updateAll(db, Column("lastUsed").set(to: latest))
            }
            try retotal(Set(times.map { clock.day(for: $0) }), db)
        }
    }

    func logUnits(_ units: Double, at time: Date) {
        defer { mirror([clock.day(for: time)]) }
        write { db in
            let drink = try unitsDrink(db)
            try Pour(drinkId: drink.id, timestamp: time, day: clock.day(for: time).number, vessel: .shot, volumeMl: units * 10, price: 0).insert(db)
            try retotal([clock.day(for: time)], db)
        }
    }

    func delete(_ pour: Pour) {
        defer { mirror([pour.dayKey]) }
        write { db in
            try pour.delete(db)
            try retotal([pour.dayKey], db)
        }
    }

    /// Removes the most recently logged drink on a day, by insertion order rather than timestamp, so undoing a
    /// backdated drink removes that one. The rowid gives insertion order; a pour's id is random and its timestamp
    /// is when it was drunk.
    func undo(on day: DayKey) {
        defer { mirror([day]) }
        write { db in
            guard let last = try Pour.filter(Column("day") == day.number).order(Column.rowID.desc).fetchOne(db) else { return }
            try last.delete(db)
            try retotal([day], db)
        }
    }

    func update(_ pour: Pour, time: Date, vessel: Vessel, volumeMl: Double, price: Double, abvOverride: Double? = nil) {
        defer { mirror([pour.dayKey, clock.day(for: time)]) }
        write { db in
            var updated = pour
            updated.abvOverride = abvOverride
            updated.timestamp = time
            updated.day = clock.day(for: time).number
            updated.vessel = vessel
            updated.volumeMl = volumeMl
            updated.price = price
            try updated.update(db)
            try retotal([pour.dayKey, updated.dayKey], db)
        }
    }

    /// Sets a day's spend manually, or clears it so spend is the sum of the drinks' prices.
    func setSpend(_ amount: Double?, on day: DayKey) {
        write { db in
            var row = try Day.fetchOne(db, key: day.number) ?? Day(number: day.number)
            row.costOverride = amount
            try save(row, db)
        }
    }

    /// Whether the mark was stored.
    @discardableResult
    func setAlcoholFree(_ dry: Bool, on day: DayKey) -> Bool {
        let stored: Void? = write { db in
            var row = try Day.fetchOne(db, key: day.number) ?? Day(number: day.number)
            row.isAlcoholFree = dry
            try save(row, db)
        }
        return stored != nil
    }

    // MARK: Drinks

    /// Saves a drink. If its strength or type changed, every day it was logged on is retotalled.
    func save(_ drink: Drink) {
        let touched = write { db -> Set<DayKey> in
            let before = try Drink.fetchOne(db, key: drink.id)
            try drink.save(db)
            guard let before, logbookDrinkEditRetotals(beforeAbv: before.abv, beforeCategory: before.category.kind, afterAbv: drink.abv, afterCategory: drink.category.kind) else { return [] }
            let days = try Pour.select(Column("day"), as: Int.self).filter(Column("drinkId") == drink.id).distinct().fetchAll(db)
            let touched = Set(days.map(DayKey.init(number:)))
            try retotal(touched, db)
            return touched
        }
        mirror(touched ?? [])
    }

    /// Adds a new drink, pinned to the Log grid at its usual size.
    func add(_ drink: Drink) {
        write { db in
            try drink.insert(db)
            try Favourite(drinkId: drink.id, vessel: drink.vessel, volumeMl: drink.volumeMl, price: drink.price).insert(db)
        }
    }

    /// Only drinks never logged can be deleted (the schema refuses otherwise); the rest can be hidden.
    func delete(_ drink: Drink) {
        write { db in _ = try drink.delete(db) }
    }

    /// The drink with this name and type, or a new one created at this size.
    func drink(named name: String, category: DrinkCategory, abv: Double, vessel: Vessel, volumeMl: Double, price: Double = 0) -> Drink? {
        write { db in try findOrCreate(name: name, category: category, abv: abv, vessel: vessel, volumeMl: volumeMl, price: price, db) }
    }

    func pin(_ serve: Serve) {
        write { db in
            try store(serve.drink, db)
            try Favourite(drinkId: serve.drink.id, vessel: serve.vessel, volumeMl: serve.volumeMl, price: serve.price).insert(db)
        }
    }

    /// Stores a generic drink the grid offered before it was ever used (`Generics`), under its fixed id.
    private func store(_ drink: Drink, _ db: Database) throws {
        guard drink.isGeneric, try !Drink.exists(db, key: drink.id) else { return }
        try drink.insert(db)
    }

    func unpin(_ favourite: Favourite) {
        write { db in _ = try favourite.delete(db) }
    }

    /// Resets every drink and Log tile to the catalogue price, for prices that drifted or were never set. Drinks
    /// the catalogue does not price are left alone, and logged entries keep the price recorded at the time.
    /// Returns how many changed.
    @discardableResult
    func resetPrices() -> Int {
        write { db in
            let drinks = try Drink.fetchAll(db)
            let favourites = try Favourite.fetchAll(db)
            let changes = logbookPriceResets(
                drinks: drinks.map { DrinkPriceIn(id: $0.id.uuidString, name: $0.name, category: $0.category.kind, vessel: $0.vessel.kind, volumeMl: $0.volumeMl, price: $0.price) },
                favourites: favourites.map { FavouritePriceIn(id: $0.id.uuidString, drinkId: $0.drinkId.uuidString, vessel: $0.vessel.kind, volumeMl: $0.volumeMl, price: $0.price) },
                currency: Catalog.currency
            )
            let drinkPrices = Dictionary(uniqueKeysWithValues: changes.drinks.map { ($0.id, $0.price) })
            let favouritePrices = Dictionary(uniqueKeysWithValues: changes.favourites.map { ($0.id, $0.price) })
            var changed = 0
            for var drink in drinks {
                guard let price = drinkPrices[drink.id.uuidString] else { continue }
                drink.price = price
                try drink.update(db)
                changed += 1
            }
            for var favourite in favourites {
                guard let price = favouritePrices[favourite.id.uuidString] else { continue }
                favourite.price = price
                try favourite.update(db)
                changed += 1
            }
            return changed
        } ?? 0
    }

    // MARK: Rebuilding

    /// Recomputes every day in one transaction, after an import or when the day-end hour changes (which moves
    /// entries between days).
    func rebuild(reassigningDays: Bool = false) {
        defer { if mirrorsToHealth { Task { await Health.shared.mirrorEverything(self) } } }
        write { db in
            if reassigningDays {
                for var pour in try Pour.fetchAll(db) {
                    let day = clock.day(for: pour.timestamp).number
                    if day != pour.day {
                        pour.day = day
                        try pour.update(db)
                    }
                }
            }
            // Rewritten in place: deleting and reinserting days would fire the sync triggers for every dry mark
            // and manual spend, resending them all from every device.
            let plan = logbookRebuild(
                existing: try Day.fetchAll(db).map(DayRow.init),
                pours: try entries(in: nil, db).map { DayPour(day: Int64($0.day), units: $0.units, kcal: $0.kcal, price: $0.price) }
            )
            for row in plan.updates { try Day(row).update(db) }
            for number in plan.deletes { _ = try Day.deleteOne(db, key: Int(number)) }
            for row in plan.inserts { try Day(row).insert(db) }
        }
    }

    /// Runs a batch of writes, such as an import, as one transaction, retotalling the touched days at the end.
    func bulk(_ body: (Database) throws -> Set<DayKey>) throws {
        let touched = try writer.write { db in
            let days = try body(db)
            try retotal(days, db)
            return days
        }
        mirror(touched)
    }

    // MARK: Internals

    /// Recomputes days from their entries. Logging a drink clears a dry mark; a day left with neither is deleted.
    func retotal(_ days: Set<DayKey>, _ db: Database) throws {
        for day in days {
            let existing = try Day.fetchOne(db, key: day.number)
            let result = logbookRetotal(
                existing: existing.map(DayRow.init),
                day: Int64(day.number),
                pours: try entries(in: day...day, db).map { PourTotals(units: $0.units, kcal: $0.kcal, price: $0.price) }
            )
            if result.delete {
                _ = try Day(result.row).delete(db)
            } else {
                try Day(result.row).save(db)
            }
        }
    }

    func findOrCreate(name: String, category: DrinkCategory, abv: Double, vessel: Vessel, volumeMl: Double, price: Double = 0, _ db: Database) throws -> Drink {
        if let drink = try Drink.filter(Column("name") == name && Column("category") == category.rawValue).fetchOne(db) { return drink }
        let drink = Drink(name: name, category: category, abv: abv, vessel: vessel, volumeMl: volumeMl, price: price)
        try drink.insert(db)
        return drink
    }

    func unitsDrink(_ db: Database) throws -> Drink {
        if let drink = try Drink.filter(Column("category") == DrinkCategory.units.rawValue).fetchOne(db) { return drink }
        try Generics.units.insert(db)
        return Generics.units
    }

    private func entries(in days: ClosedRange<DayKey>?, _ db: Database) throws -> [Entry] {
        var request = Pour.including(required: Pour.drink)
        if let days { request = request.filter((days.lowerBound.number...days.upperBound.number).contains(Column("day"))) }
        return try request.asRequest(of: Entry.self).fetchAll(db)
    }

    private func save(_ row: Day, _ db: Database) throws {
        if logbookDayAfterEdit(row: DayRow(row)).delete {
            _ = try row.delete(db)
        } else {
            try row.save(db)
        }
    }

    /// Mirrors changed days to Health after the transaction, never inside it, so the log never waits on Health or
    /// fails with it.
    private func mirror(_ days: Set<DayKey>) {
        guard mirrorsToHealth, !days.isEmpty else { return }
        Task { await Health.shared.mirror(days, self) }
    }

    @discardableResult
    private func write<T>(_ body: (Database) throws -> T) -> T? {
        do {
            let result = try writer.write(body)
            // Widgets run in a separate process and are not notified of writes to the shared file.
            WidgetCenter.shared.reloadAllTimelines()
            return result
        } catch {
            Logger(subsystem: "cc.blit.groglog", category: "logbook").fault("Write failed: \(error)")
            assertionFailure("Write failed: \(error)")
            return nil
        }
    }
}

nonisolated extension Day {
    init(_ row: DayRow) {
        self.init(number: Int(row.number), isAlcoholFree: row.isAlcoholFree, units: row.units, kcal: row.kcal, cost: row.cost, count: Int(row.count), costOverride: row.costOverride)
    }
}

extension DatabaseContext {
    /// Writes for views, which find the database in the environment.
    func logbook(_ prefs: Prefs) -> Logbook {
        Logbook(writer: try! writer, clock: prefs.clock, mirrorsToHealth: prefs.mirrorsToHealth)
    }
}
