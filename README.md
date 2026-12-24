<img alt="" src="site/public/icon-256.png" width="96">

# GrogLog

A fast, local-first iOS drink tracker built around cutting down. Log in one tap, see the day as a running total against yesterday and your usual, and taper with a daily budget that works from what you drink.

Written because Drinkaware's Drink Coach is low-friction but slow, allows one drink per type, can't graph, can't export, and treats a forgotten day the same as a dry one.

## Decisions worth knowing

- **Unlogged ≠ dry.** A day only counts as alcohol-free when you mark it. Gaps show as `?` in the calendar, stay out of averages, and are labelled `not_logged` in exports so an LLM doesn't read a blackout as a good day.
- **Days end at 5am** (configurable). The 1am pint belongs to the night it was part of.
- **A drink is what it is; size is how you had it.** A drink holds name, type and strength (Staropramen, beer, 5%). A Log-grid tile is a drink in a size at the price you usually pay; a log entry is a drink in a size at the price you actually paid. Fixing a drink's name or ABV fixes everything logged as it; prices are copied because they change. Sizes come from the type (beers get pints, cans and bottles, never a wine glass), joined by any the catalogue lists for that drink, since Buckfast is drunk by the 750 ml bottle and not as a fortified-wine pour. Generic drinks use Drinkaware's standard strengths (beer 4%, cider 4.5%, wine 12%, spirits 40%) and are editable.
- **The catalogue is a starting point.** UK brands with their usual serves at their label strengths; picking one copies it in as your own drink, editable from then on. A brand brewed at two strengths is two entries (`Sharp's Doom Bar` 4%, `Sharp's Doom Bar (bottle)` 4.3%) because a drink is one strength. Every serve carries a starting price on one convention: a pint, a glass or a measure is what a London bar charges, a can or a bottle what a supermarket does. The Belgians are the exception, priced as a bar pours them because that is how they are drunk. The convention is a fudge (the same bottle is £30 in a shop and £200 in a club) and holds until prices know where you are. Most figures are looked up; the kinds that can't be are marked in `core/src/catalog_data.rs`, since pubs price draught by tier rather than by brand, mainstream lager and cider don't sell as single cans here at all, and only one London Belgian bar publishes what it charges. Two ranges sit outside the convention because there is only one place to buy them: Aldi and Lidl's own labels at shop prices, and Wetherspoon's list at one pub, The Watch House in Lewisham, since the chain prices every pub separately.
- **The grid is yours.** Anything logged that day comes first, most recent first, then the favourites (drink + size) in the order you pinned them, then up to six drinks you usually have at this time, then the generic drinks in their common sizes in a fixed order (beer, stout and cider, the wines, fizz, spirits, then the rarer kinds), then Units; nothing appears twice. The generics are built in rather than seeded: each has a fixed id, the same on every device, and becomes a stored drink only when first logged or pinned, so a fresh install stores and pins nothing and favourites are only what you star. A stored generic, edited or hidden, stands in for its built-in one. Tap logs it; long-press picks a specific drink of the same type, overrides the size or the strength for that round, stars it onto the grid, or logs several earlier. A tap never reshuffles the grid, and pinned tiles never move, so they can be found by position.
- **What is usual depends on when.** A drink's claim on the grid is how often it was logged at a similar moment: within an hour or two of the time into the drinking day, on the same weekday or at least the same kind of day (Friday and Saturday nights against the rest), with a small boost for the same date in the month, where paydays show. Each past drink's weight halves every 45 days, so a changed habit takes over within weeks. A drink needs about three similar recent nights (a night counts once however many rounds it held) and a quarter of the leading drink's weight to count as usual for the moment, so a one-off stays off the grid. Any room left goes to the drinks had on about two or more recent nights at any time, most first, so the grid reflects what you drink even at an hour you rarely do. Search results are ordered the same way. A plain scoring rule rather than a trained model, because a few hundred drinks a year is too little to train on and the rule can be read, tested and kept identical on both apps; the scoring is in `core/src/picker.rs`.
- **Charts show the shape of the day.** Day, week and month charts are running totals that step at each drink, so a heavy night is a steep climb. Progress charts give each day's units a bar at its own height, with the budget and the plan ahead as lines; today's bar is faded because the day is not finished. A day inside its budget reads teal, over it orange, and at twice it or more red, so red stays rare enough to mean something after a taper is reset. With no goal at all, a day is read the same way against the guideline's daily share (two units, a seventh of 14 a week), since keeping a log without a plan still has the guideline to go by. Once a goal is set, the days before it starts are purple, darker the more was drunk up to 15 units: they predate the plan, and judging them against the guideline would paint a heavy drinker's whole history red. The colours differ mostly in hue, so with Differentiate Without Colour on, a day over its budget also carries `!` and twice over `!!`, in the calendar and on the progress bars. Holding and dragging across a progress chart reads that day from the log: its units, its budget, and whether it was dry or never logged, since a missing bar could be either. A dry day gets a green band behind its slot on the progress charts and a light that sweeps across its calendar tile now and then, since the day the app is there to encourage should not look like a gap or an ordinary tile. Marking one by hand sets off confetti. Reduce Motion keeps the tiles still and drops the confetti.
- **Units as an item.** When you only know a total (another app, a night you didn't log), log "Units" directly.
- **Heart readings answer to the night before.** Overnight HRV, resting heart rate and heart rate while asleep are read from Health, whichever device wrote them, and filed under the drinking day they followed, 8pm to 8pm on a 5am day end, so a heavy Friday's damage lands on Friday's bar and not Saturday's. Daytime HRV spot readings are left out. Heart rate while asleep takes only the readings inside an asleep stage, so time awake in the night doesn't count, and only those nights' heart rate is fetched, since a watch writes one every minute or two. Everything Health holds is read, however far back, so the weekly bars carry on from before the log began. A night with no reading is missing, not zero, and a week's average needs three nights before it's drawn; a gap is crossed by a faint dashed line, which joins the readings either side and claims nothing about what's between. Weekly progress carries each night as it came, sleeping rate included since it is the nearest to the night itself, to show what one evening costs. Monthly progress carries HRV as the week up to each night, because a night's HRV swings too far to follow across a month, and resting rate night by night, since it moves slowly enough that each night reads on its own and the trend shows through. The weekly bars carry averages, because recovery from a run of heavy nights is slow and only shows over weeks. Garmin Connect writes resting rate to Health but not HRV. Health labels every HRV as SDNN whatever the device measured, so the numbers compare only with themselves.
- **A catalogue price is in the currency you drink in.** A drink carries its home market's price in that market's money, and pounds too where it's sold in the UK. A drink with no price in your currency is converted at a dated snapshot of the ECB's rates rather than fetched live: a catalogue price is a starting figure that becomes yours when it's copied in, and pricing a pint shouldn't need a connection.
- **Spend can be set for a whole day.** A round-by-round price is a chore on a big night; set what the day cost and it stands in for the drinks' prices everywhere, until you clear it.

## Layout

| Tab | What for |
|---|---|
| Log | The picker for today. Search, tap, long-press, undo. |
| Calendar | History; tap a day to see or backfill it, long-press to mark it dry. |
| Day | Running units through the day vs yesterday and the week's average day, the day's budget draining, and what it cost. |
| Reports | Weekly and monthly progress (daily units against the budget, with the fortnight ahead, scrollable and pinchable, and heart readings when Health has them), sleep by stage against the evening before, this week and this month against earlier ones, weekly bars, streaks, spend. |
| Setup | Goal, drinks, day end, currency, export/import. |

Two widgets, both reading the same log: a Lock Screen accessory showing today against the budget that opens onto Log, and a Home Screen one whose tiles log a drink where they stand.

## Data

SQLite via [GRDB](https://github.com/groue/GRDB.swift), built to stay instant after years of heavy use:

- **Day totals are stored, entries are fetched by day.** Each `day` row holds a drinking day's units, kcal, cost, count, dry mark and any hand-set spend: a few hundred rows a year. Calendar, Reports, budgets, streaks and projections read only these. Individual `pour`s are indexed by day and fetched only for the days on screen.
- **Every write is one transaction through `Logbook`.** Log, undo, edit, mark dry, change a drink: the affected days are recomputed from their entries in the same transaction. Totals are always derived, never incremented, so they can't drift; `rebuild()` is the same arithmetic over everything.
- **Logging is an `AppIntent` too.** Shortcuts, the Action Button and widgets reach the same `Logbook` transaction as a tap on the grid, so there's no second write path to keep in step.
- **Screens observe the database.** `GRDBQuery` requests (`Queries.swift`) re-run after each commit, so every screen updates the moment a write lands, whoever made it. Tracking is by table, so a drink logged today re-runs every entries request in the app; a fetch that comes back unchanged isn't delivered, and charts and calendar cells sit on plain values so a commit that doesn't change what they show doesn't lay them out again.
- **The log lives in the app group**, not the app's own container: a widget is a separate process and sees only what's shared. A log written before there were widgets moves across on first launch, its write-ahead log folded in first so one move carries everything; if the move fails the old file is still the log.
- **Migrations are explicit and append-only** (`AppDatabase`). The database is never erased to change its schema.
- **Days are integers.** `DayKey` is days since 1970 with pure civil-date arithmetic; each entry stores the day it counted towards when logged, so timezones don't move old nights.
- `ScaleTests` loads three years at 20 drinks a day of one drink in one transaction, then times taps, a screen's worth of reads, and a full rebuild.

Records are plain structs: `Drink` (what it is), `Favourite` (a drink + size + usual price on the grid), `Pour` (a drink + size + price paid), `Day` (a day's totals); `Entry` joins a pour to its drink. `Ledger` is read-only maths over days, `Logbook` owns writes. Views take a `Ledger` and don't group data themselves.

## Export and import

Setup › Data exports:

- **Markdown:** a readable log with the time each drinking day starts.
- **JSON backup:** everything, re-importable. Import merges: existing drinks, pours and days with drinks are never touched, so re-importing is safe. If a pour appears twice in one file, the first copy wins.

The JSON import is lenient enough to hand-convert other apps' data; see [docs/IMPORT.md](docs/IMPORT.md).

Setup › **Copy to Health** mirrors drinks and calories into Apple Health as they're logged. Health counts standard drinks of 17.7 ml of alcohol against a UK unit's 10 ml, so the figures are converted. It is a mirror and never a source: a changed day is rewritten whole from the log, so edits, undos and corrected strengths carry across and the copy can't drift; turning it off takes GrogLog's entries back out. A widget's tap logs in the widget's own process, which can't reach Health, so the app catches those days up when it next comes to the front.

Setup › **Heart readings from Health** and **Sleep from Health** read heart rate, HRV and sleep stages for Reports. They are separate because each is its own permission in Health and its own card's worth of screen. Reading only; nothing is written back. A night recorded by two devices takes the one that recorded more sleep, since adding them would double it.

## iCloud sync

The log syncs through the user's private CloudKit database with `CKSyncEngine` (`GrogLog/Sync`), so it survives a lost phone and there is still no GrogLog server.

- **Triggers, not call sites, record changes.** Every write to `drink`, `favourite`, `pour` and the hand-set parts of `day` notes the row in `syncPending`, from whichever process made it. A widget's tap is queued by the database and sent when the app next comes to the front.
- **What is sent is read when it goes.** A pending row names a record, not an operation: if the row exists it is saved, otherwise deleted. Totals are never synced; each device works them out from the entries.
- **One JSON payload per record.** Each record carries the row as JSON, so a new column needs no CloudKit schema change.
- **Logs merge.** Pours, drinks and tiles have random ids, so two phones' logs combine rather than overwrite. Drinks with the same name and type (a Beer stored under its fixed id on one phone and under a random one by a version that seeded it on another) become the one with the lowest id, which every phone picks without asking the others. The later edit wins a conflict; a drink deleted on one phone while logged on another comes back.
- **A fresh install has no grid of its own to send.** Unpinning a tile deletes its row, so nothing records that a tile was removed, and a seeded copy would come back on every device. Fresh installs now pin nothing; the `syncSeeded` hold-back that kept an older version's seeded tiles from iCloud until the first fetch stays for installs that seeded before.
- **Nothing is deleted on the way out.** Signing out of iCloud, turning sync off or the zone disappearing leaves the phone's log alone; it goes up whole on the next sign-in.

Settings that belong to the log (goal, currency, the hour the day ends) sync separately through `NSUbiquitousKeyValueStore` (`SettingsSync`); the Health switches stay per device, since each device grants its own Health permission.

`SyncTests` plays iCloud by passing one in-memory log's records to another.

## Shared core

The logic both apps depend on lives in `core/`, a Rust crate that uniffi exposes to Swift and Kotlin. It holds what must not differ between platforms: what a day is, what a unit is, the ledger and goals, and the backup format with the planning of a restore. Each app keeps its own presentation and storage (SwiftUI and GRDB, Compose and Room) and passes the core plain values. Calls take and return whole records: curves, backups and restore plans cross the boundary once, not once per drink. Per-day questions such as a calendar cell's status are single calls, which measure well under a microsecond on iOS and a few microseconds on Android; `ScaleTests` times a screen's worth of them on both. Anything that needs a timezone stays native, which hands the core the wall-clock date and hour it sees.

`mise run core-apple` builds it for iOS and wraps it in a Swift package under `core/out`; Gradle builds it for each Android ABI with cargo-ndk, and for the host so the JVM tests can load it. Neither output is committed. The Rust tests are `cargo test`.

## Building

```sh
mise install            # xcodegen, cargo-ndk
mise run core-apple   # the Rust core, which the project links
xcodegen generate
open GrogLog.xcodeproj
```

Builds with Xcode 27 (App Store uploads need the iOS 27 SDK from April 2027) and runs on iOS 26 and later. The app icon is rendered from the pint glyph by `mise run render-icon`. `mise run shoot <dir> [light|dark]` builds, launches in demo mode (`-demoMode YES`) and screenshots every tab (`-tab <name>` picks the starting tab). Debug builds have Setup › Developer › Demo mode, which swaps in an in-memory store of sample data and leaves your log alone.

`mise run phone [Debug|Release]` builds, installs and launches on the connected iPhone; installing over the app keeps its data.

Tests: `xcodebuild -scheme GrogLog -destination 'platform=iOS Simulator,name=iPhone 18 Pro' test`.

CI checks what each pull request changes on Linux; every push to `main` also runs the iOS tests, then delivers the apps it changed to TestFlight and Google Play's internal track; see [docs/releasing.md](docs/releasing.md). The App Store listing is kept in [docs/app-store.md](docs/app-store.md), and the Google Play listing, its declarations and the Android release path in [docs/play-store.md](docs/play-store.md). The website, groglog.io, links to the App Store listing and the latest release's APK, and is `site/`, described below.

## Website

`site/` is an axum app whose askama templates [sandō](https://github.com/radiosilence/sando) prerenders into `site/dist/`; nano-web serves the result from an image that jaritanet deploys. Its pipeline, `.github/workflows/site.yml`, is separate from the apps', so publishing the site needs no app release or test run. It is a cargo workspace of its own, so the apps' lockfile and checks do not include it. From `site/`, `mise run dev` serves it on 127.0.0.1:3000 and shows each change in the open page, and `mise run build` writes `dist/`.

- **`/privacy.html` and `/support.html` are permanent addresses.** Released versions of the apps and both store listings link to them.
- **The privacy policy is one file, `site/templates/policy.html`.** The Android app packages it for Health Connect's permission screens, so it holds plain HTML and no template syntax.
- **The comparison at `/compare/` carries the date it was checked.** Its facts are in `site/src/compare.rs`, which the home page's short table reads too. They come from each app's store listings, privacy policy and help pages; a change to a cell means checking its source again, and a full check moves the date. A feature the pages do not mention gets a dash rather than a “No”, since the app may have it.
