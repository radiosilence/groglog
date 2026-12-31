# Changelog

## 1.4.3

### Internal

- **Android tests download from Google's mirror.** Maven Central rate limits the CI runners, which failed every test that needs Robolectric.
- **Cargo dependencies updated.** `tokio`.
- **Cargo dependencies updated.** `uniffi`.
- **Cargo dependencies updated.** `sando`.
- **Cargo dependencies updated.** `sando`.

## 1.4.2

### Internal

- **Dependencies are updated.** Every crate moves to its newest compatible release that is at least three days old. `cargo audit` now runs on every push to `main`, and a release waits for it.
- **Pull requests skip the website build.** Pull requests run formatting, lint and tests; the website's prerender runs on `main`.
- **The README begins with the logo.** It is the application's own icon, so the repository can be told by it on GitHub.
- **Templates are formatted with askama-analyzer 0.9.0.** What they render does not change.
- **The website is built with sandō 0.6.0.** The crate, `sdo` and the shared tasks move from 0.5.1. The pages are unchanged.
- **The website is built with sandō 0.12.0.** The crate, `sdo` and the shared tasks move from 0.6.0. The pages are unchanged.
- **Lint passes on Rust 1.101.** The core no longer uses a closure where a value will do.

## 1.4.1

### Fixed

- **Running totals.** Weekly and monthly charts step at each drink. Past days use weekday labels, and Setup and Markdown exports show the full day boundary time.

### Internal

- **App Store What's new for 1.4.0.** The listing's release notes describe the keypad, above the changes since 1.1.1, the last version on the App Store.

## 1.4.0

### Changed

- **Entering figures.** Tapping a strength, size, price or number of units opens a large keypad made for that figure, in place of a small text field. Digits fill in from the right, so 4, 6 is 4.6% and 6, 5, 0 is £6.50, and the first one replaces what was there. Strengths and units are entered to one decimal place.

### Internal

- **The comparison shows what only GrogLog does, and what others charge for.** [groglog.io/compare](https://groglog.io/compare/) adds AlcoGrip, Drinker's Helper, Accountable and Drylendar, compares free and paid apps in a table each, and covers tapering plans, budgets, widgets, the drink catalogue and health readings. Its facts are in one file, which the home page reads too.
- **The website has a pipeline of its own.** `site.yml` checks, publishes and deploys groglog.io, so a change to the site no longer waits for the apps' tests or an app release, and an app change no longer includes the site's jobs.

## 1.3.0

### Internal

- **Pull requests run the checks on Linux and build nothing.** The iOS tests, the Android bundle and the site's image run on main, where TestFlight waits for the iOS tests, so a pull request no longer holds a macOS runner.
- **A release goes to the public TestFlight group.** Its build is added to the group and submitted for beta review once processed, where before that was done by hand and the public link stayed on 1.1.1.
- **The comparison covers more features, and the home page carries a short one.** [groglog.io/compare](https://groglog.io/compare/) adds charts, widgets, health apps and reminders, and the home page lists each app's price, whether it needs an account and whether it collects data.
- **groglog.io is built with sandō, and compares GrogLog with other apps.** Its pages are askama templates rendered by a small axum app, which `sdo build` crawls into the files the image serves, so assets get hashed names and a broken link fails CI. A new page, [groglog.io/compare](https://groglog.io/compare/), sets GrogLog beside eight other drink trackers on cost, privacy and features. The TestFlight link on the home page is centred. The privacy policy's text is now `site/templates/policy.html`, which the Android app packages.

## 1.2.6

### Added

- **Egyptian and more Japanese beers.** The catalogue lists Stella (the Egyptian lager, in cans and 330 ml and 500 ml bottles), Sakara Gold, Sakara El King at 10% and 15%, Meister Max and Luxor Classic, priced from Egyptian shop prices, and Kirin Ichiban, Orion, Yebisu and Suntory The Premium Malt's. The generic Beer on the Log grid offers a 500 ml bottle.
- **Alcohol-free days are celebrated.** Marking a day dry sets off confetti and a badge, dry days glisten in the calendar, and the progress charts light them with a green band. Reduce Motion keeps all of it still.

### Fixed

- **TestFlight builds say what they add.** A build's What to Test is the changelog since the latest release, as plain text, or the release's own entries for a release build; a build from main showed the last release's section.

### Internal

- **Tasks are mise file tasks.** `just` is gone: each task is a script under `mise-tasks/`, listed by `mise tasks`, with its arguments in `mise run <task> --help`.
- **Shared release tasks.** `changelog`, `release` and a new `unreleased` (what is waiting to be released; exit 1 when nothing is) come from radiosilence/repo-tools at a pinned commit, in place of copies that had drifted.
- **Shared tasks from repo-tools' main.** `changelog`, `unreleased`, `release`, `fmt`, `audit` and `setup:hooks` come from radiosilence/repo-tools as a whole directory, so new shared tasks arrive without a change here; a task of the same name here still wins.
- **The shared release task.** `mise run release` is the one radiosilence's repositories share; the workspace version in `Cargo.toml` follows `MARKETING_VERSION`, which the release raises with it.
- **App Store notes for 1.2.6.** The listing's What's new describes the changes since 1.1.1, ready for `mise run store listing`.
- **CI builds with Xcode 27.** The iOS tests and the TestFlight archive run on GitHub's Xcode 27 image, since uploads to App Store Connect need the iOS 27 SDK from April 2027.
- **Cargo dependencies updated.** `cargo update` moves 4 crate(s) to their newest releases: `getrandom`, `memchr`, `r-efi`, `serde_json`.

## 1.2.5

### Added

- **Android download on groglog.io.** The site links to the APK of the latest release.

### Changed

- **Red is kept for the heaviest days.** A day over its budget is orange, and turns red only at twice the budget or more. With no goal, the guideline's two units a day stands in for the budget. Once a goal is set, the days before it starts are purple, darker the more was drunk, so a log that predates its taper no longer reads as a wall of red. With Differentiate Without Colour on, `!!` now marks twice the budget.

### Internal

- **Cargo dependencies updated.** `cargo update` moves 21 crate(s) to their newest releases: `anstyle`, `anyhow`, `bumpalo`, `bytes`, `clap`, `clap_builder`, `clap_derive`, `clap_lex`, `errno`, `hashbrown`, `itoa`, `pin-project-lite`, `rustc-hash`, `serde_spanned`, `syn`, `toml`, `toml_datetime`, `toml_parser`, `toml_writer`, `uuid`, `winnow`.

## 1.2.4

### Internal

- **Releases attach `GrogLog.apk`.** Each release also carries its APK under a fixed name, so `releases/latest/download/GrogLog.apk` always gives the latest, and a retried release no longer tries to change one that is already published.
- **Builds use the latest stable Rust.** `rust-version` is removed from the manifests, so dependency resolution targets the toolchain in use instead of holding crates back for an old compiler; `rust-toolchain.toml` follows `stable` instead of a fixed release.

## 1.2.3

### Changed

- **Monthly progress draws resting heart rate night by night.** Each night's resting rate is a point on its own day rather than the mean of the week up to it, so a heavy evening shows the next morning. HRV stays a 7-night average there, since a single night swings too far to follow across a month.
- **The Log grid brings up what you usually drink at this time.** After the day's drinks and your favourites, which keep their pinned order, come up to six drinks you have often had at this time of day on this kind of day, topped up with the ones you have had on the most recent nights, then the generic drinks. Search results are ordered the same way. A weeknight cider and a Saturday champagne each come up on their own nights without being pinned.
- **The generic drinks are built in, and nothing starts pinned.** The Log grid always ends with the generic drinks in their common sizes (a pint, a half, cans and bottles of beer; 125, 175 and 250 ml glasses and a bottle of wine) and Units, less any already shown above them, so favourites are only the drinks you star. A generic is kept as one of your drinks only once you log or pin it, and one you have edited or hidden stays that way. Widgets and shortcuts offer the generic drinks until something is pinned.

### Fixed

- **The week and month charts carry on through dry days.** This week's and this month's lines used to stop at the last drink, so after a few dry days the marker still sat on the day of that drink. The line now holds flat up to the present, with the marker on today.
- **A drink logged from search comes to the front of the grid.** It used to join the end once the search was cleared, behind the favourites. Units, which older installs had pinned and could not unpin, now keeps its place after the generic drinks.

### Internal

- **Release script recuts a stale branch.** `scripts/release.sh` deletes a release branch whose PR was closed or merged, locally and on origin, and cuts it again from origin/main; a branch with an open PR still stops it.
- **A release run is no longer cancelled while it waits to move the image tag.** A concurrency group holds one pending job and cancels it when another queues, so release runs now wait in a group of their own.
- **iOS CI takes at most one macOS runner per run.** The changelog and core checks run on Linux; a pull request runs the app's tests on macOS only when it changes something the app is built from, and a push to `main` uploads to TestFlight without testing again.
- **One CI/CD pipeline.** The Android, iOS and site workflows are one, `ci-cd.yml`, whose jobs run only for what a change touches and end in a single `Checks` status. On `main` the delivery jobs run after it, ship the bundle and APK the checks built, and the release is retried by running the workflow by hand.
- **Workflows are linted.** Pull requests that touch `.github/workflows` or `.github/actions` run actionlint, with shellcheck on the `run:` scripts.

## 1.2.2

### Fixed

- **Stepped taper dates.** The dates a stepped taper reaches its target and a level low enough to stop from now follow the pace it quickens to as the budget falls. They were projected at one fixed pace, which from a heavy starting point could put them a fortnight or more out. Backups carry the corrected date as `projectedStop`.

### Internal

- **Catalogue brands on Android carry no price table.** Nothing read it; prices are asked of the shared core when they are needed, as on iOS.
- **Backups in the shared core.** Reading, writing and merging a backup is done once, in Rust, for both apps; the file format is unchanged. On iOS an entry timed after today is now exported and imported, as it already was on Android.
- **One catalogue.** The drink catalogue, its price lookups and the exchange rates now live in the shared Rust core, so both apps read one table and the Kotlin copy is no longer generated from the Swift one.
- **Ledger and goals in the shared core.** Day totals, streaks, weekly figures, the budget tapers and their projections, and the running-total curves are computed once in Rust for both apps. What is stored and synced is unchanged.
- **Release PRs are titled `release: vX.Y.Z` and can be opened from CI.** The title matches koan and sift; `gh workflow run release.yml` opens the PR as `just release` does, and a merged or closed PR gives up its queued runs.

## 1.2.1

### Changed

- **Weekly average follows your days more closely.** The average line on the Day chart is smoothed over about half an hour instead of several hours, so it keeps the shape of when you usually drink.

### Internal

- **A manual Android run no longer cancels, or is cancelled by, a push's.** It has its own concurrency group, so checking the release APK cannot interrupt a Play upload.
- **Merging a release PR publishes the GitHub release.** A push to `main` whose version is newer than the latest release builds the signed APK from the commit that raised it and publishes the release, with the changelog section as its notes.
- **iOS workflow renamed.** The CI workflow that tests the iOS app and uploads it to TestFlight is now called iOS, matching the Android one.
- **Shared core.** Date parsing, the day rules and unit maths now live in one Rust crate used by both apps, so they cannot drift apart. Other logic moves across in later changes.

## 1.2.0

### Added

- **GrogLog for Android.** A native Android app with the same log: logging in one tap, the calendar, the day against its budget, reports, and a goal that tapers. It follows the wallpaper's colours, adds widgets, a Quick Settings tile and launcher shortcuts, and can copy calories to Health Connect and read heart and sleep from it. The log stays on the phone. A JSON backup moves it between Android and iOS in either direction.

### Internal

- **Android Reports and Health Connect.** The Android port has the Reports tab and reads heart and sleep from Health Connect, copying each drink's calories back as nutrition, since Health Connect has no record for alcohol.
- **Google Play listing and releases.** The listing, the Play Console declarations and the path to production are in `docs/play-store.md`; CI releases each Android build on `main` to the internal track through `scripts/play.py`.
- **Android takes its look from Material 3 Expressive.** Surfaces and controls follow the wallpaper on Android 12 and later, with a scheme generated from GrogLog's amber elsewhere; the budget is a thick rounded progress indicator; motion uses the Expressive spring scheme. Colours that carry meaning (budget, heat, charts) stay fixed. This pins material3 to 1.5.0-beta01, since the BOM's 1.4.0 keeps those APIs internal.
- **GitHub releases carry the Android APK.** Publishing a release builds a signed APK from its tag and attaches it, for installing without Play.
- **Android signing material defaults to the Claude vault.** The upload keystore and the Play service account are stored there unless `VAULT` says otherwise.
- **Android takes its version from `MARKETING_VERSION`.** `project.yml` is the one place a version is raised, and the Android workflow can be run by hand to build and sign the release APK without publishing it.
- **Pull requests no longer regenerate CHANGELOG.md.** A PR adds its fragment and the release PR writes the file, so open PRs do not conflict on it; TestFlight and Play notes are assembled from the fragments.
- **`just release` opens the release PR.** `just release patch|minor|major`, or an exact version, raises `MARKETING_VERSION`, cuts the changelog and opens the PR, instead of the two manual steps.

## 1.1.1

### Added

- **Inch's in a 440 ml can,** at the 4-pack's per-can price.
- **Accessibility.** Drink tiles, calendar days and the charts read their figures to VoiceOver; larger text sizes reflow the drink grid, totals and legends instead of clipping; with Differentiate Without Colour on, over-budget days are marked with a symbol as well as a colour.
- **Log a drink at its own strength.** The long-press sheet takes a strength or a unit count for that round, so a guest ale can be logged as Beer at the pump clip's figure without creating a drink for it. The drink and its other entries keep their own strength, and an entry's strength can be corrected afterwards from the Day screen.
- **Drag across a progress chart to read a day.** Hold and drag on Weekly or Monthly progress to see that day's units, its budget, and whether it was dry or not logged.

### Changed

- **One heart reading at a time on Reports.** HRV in ms and heart rate in bpm shared one scale and each line used a thin band of the chart; chips under each chart, in the readings' colours, choose which is drawn, on its own scale with the axis in its colour.
- **Tapping the Day tab again returns to today.**
- **Earlier weeks and last month are drawn faint on Reports,** fading with age as earlier days do on the Day chart.
- **Tapping a field puts the cursor at the end,** so a figure is corrected by deleting back rather than by placing the cursor inside it.
- **The widgets look like the app.** Home Screen tiles draw each drink's glass to scale as the Log grid does, the day's total and its budget line are coloured by how the day is going, and the Lock Screen ring drains with the budget like the Day screen's bar. Lock Screen widgets show the figures without the word "units", since anyone near the phone can read them.

### Fixed

- **"Last month by day N" appears only when last month has a logged day by then,** so unlogged days are not read as a dry start to the month.
- **A drink can be logged in any size the catalogue lists for it,** not only its type's usual sizes, so Buckfast is offered in its 750 ml bottle from the long-press sheet.
- **Reinstalling no longer brings back unpinned Log tiles.** A fresh install holds its starting tiles back from iCloud until the first sync has fetched, and drops them if iCloud already holds one.

### Internal

- **CI signs with one stored Apple Development certificate.** Without one on the runner, automatic signing had Apple issue a certificate per run until the account reached its limit and uploads stopped.

## 1.1.0

- A drink logged from a widget while the app is writing, or the other way round, waits for the other write to finish rather than failing and being lost. Commits no longer wait on a sync to storage, and starting the app or refreshing a widget no longer takes the write lock to check whether the log needs seeding. Entries are indexed by day and time together, so they are read in order without a sort.
- Reports no longer stalls on returning to it with years of watch data: heart and sleep history is read and filed off the main thread. Copying the log to Health, checking what is waiting to sync and rebuilding day totals do less work, and a rebuild no longer sends every dry day and hand-set spend back to iCloud.
- A goal switched back on starts today; it had kept the date it was last on, or first launch, and opened weeks into its cuts. "Use my last 4 weeks" re-checks the pace against the new starting figure.
- A change made on this phone to an entry or day survives another phone's deletion of it; unticking a dry day elsewhere had wiped a spend typed here. Widgets refresh when changes arrive from iCloud.
- Widgets and Shortcuts no longer offer the Units tile, which could only log exactly one unit.
- "Last week by now" is hidden when last week has nothing logged, instead of showing the week before.
- Backfilling several drinks on a past day keeps them on that day.
- Money entry works in currencies without minor units, such as yen and won.
- The Day chart's week-average figure is the unsmoothed mean at that time; only the line is smoothed.
- Importing a backup refuses a day-end hour outside the day and dates that do not exist or are in the future, any of which could have crashed the app on every later launch, and files over 50 MB. An import that changes the day-end hour moves logged drinks onto the right days, as changing it in Setup does.
- The site's search and share descriptions say the log syncs through the user's own iCloud, matching the page.
- CI pins its tools and the store script's Python packages to exact versions, since they run with the App Store Connect key, and only the site's build job can push images.
- Sake, soju, shochu, umeshu and baijiu carry the kind in their names, so searching for "sake" finds them.
- Sake, umeshu, shochu, soju, makgeolli and Moutai; Sapporo, Hitachino Nest, Cass, Leo and Beerlao. More whisky (Macallan 18, Oban, Uigeadail, Quarter Cask, Springbank, Yamazaki 12, Kavalan, Amrut, the Irish pot stills and more bourbon), the liqueurs and amari a bar keeps (Chartreuse, Heering, Advocaat, Midori, Frangelico, Galliano, St-Germain, Fernet, Montenegro, Averna), Graham's Six Grapes and Somersby. Seven Bro7hers Easy IPA at Wetherspoon.
- House pours to search by: vodka, gin, whisky, bourbon, white, dark and spiced rum, brandy and cognac.
- Whisky: about fifty more, from Grant's and Teacher's through the Speyside and Islay malts to Redbreast, the bourbons, Japanese blends, Penderyn and Cotswolds. Cognac and brandy, the better-known gins, vodkas, rums, Patrón and a mezcal, and De Kuyper Cherry Brandy, Drambuie and Licor 43.
- Balkan and Central European spirits at UK specialist shops' prices: Maraska and Badel pelinkovac, Gorki List, šljivovica, travarica, loza, Maraschino, vinjak, Bulgarian rakia and pelin, Unicum, Becherovka, slivovitz, Ouzo 12, Metaxa, Yeni Rakı and tsipouro.
- Vermouth, port and sherry by name (Martini, Noilly Prat, Lillet, Taylor's, Cockburn's, Tio Pepe, Croft), Freixenet, Mionetto, Chandon and Nyetimber, Dassai 45 sake, Chamisul soju, erguotou, Chang and Saigon beer, Thatchers Rosé, Old Mout Berries & Cherries and Crabbie's.
- Supermarket wine: 47 bottles at their regular single-bottle price, from French, Italian and Spanish appellations to the brands on every shelf, such as Yellow Tail and Whispering Angel. A glass is priced as its share of the bottle.
- Closing "Where this comes from" no longer closes the Goal sheet with it, which discarded the goal being edited.
- A search on the Log screen with no matches says so and offers to add the drink under the name searched for. Absinthe is in the catalogue, at 68%.
- A goal that starts at or under the level low enough to stop says it is already there, rather than giving the start date as the day it gets there.
- TestFlight builds carry the changelog as their What to Test notes.
- `just store review-attachment FILE` attaches a file, such as a screen recording, for App Review.
- `just store withdraw` takes a version out of review, so a newer build of it can be submitted.
- Setup links to the privacy policy and support page, and shows the version and build number, so a TestFlight report can say which build it came from.
- iCloud sync (1.1.0): the log is kept in your own iCloud account, two phones' logs merge rather than overwrite, and turning sync off or signing out deletes nothing. The goal, currency and day-end hour sync through iCloud's key-value store while the Health switches stay per phone; the privacy page says where the copy lives and how to remove it.

## 1.0.0

- The first App Store release.

- Tapping the Calendar tab while on it goes to this month. It had gone to the top, which is the oldest month shown.

- Portobello: London Pilsner, Notting Helles, V.E.S.P.A., Stiff Lip, Polari, Westway, Star and Market Porter. Westway is 3.8% on cask and 4% in the bottle, so it is two entries.
- groglog.io: a home page, privacy policy and support page, with the App Store screenshots.

- Builds go to TestFlight: every push to main that passes the tests is signed and uploaded by CI. The App Store listing, its screenshots and the export-compliance answer are set up alongside. `just store` drives the listing, screenshots and review submission from the terminal, from `docs/app-store.md`.

- Tiny Rebel: Clwb Tropica, Rebel IPA, Neon Drift, Cali Pale, 313 Craft Lager, Easy Livin' and Coal Drop, at the brewery's own single-can prices.
- Signature Brew's current core range: Roadie IPA and Haze Machine join Studio Lager and Backstage IPA, with the 440ml cans the brewery now sells. Backstage is 5.2%, the brewery's current figure, down from 5.6%.
- More British beer: Fuller's bottles (1845, Golden Pride, Honey Dew, Griffin Gold, Black Cab, Imperial Stout, Vintage Ale), Gale's HSB and Seafarers, Dark Star's American Pale Ale, Revelation and Espresso, St Austell's Korev, Big Job, Cornish Best, Hicks and Mena Dhu, Nicholson's Pale Ale, Master Brew and Whitstable Bay, Robinsons' Dizzy Blonde, Trooper and Old Tom, Hooky Gold and Mild, the Thwaites range, Courage Best and Directors, Butty Bach, HPA, Summer Lightning, Rebellion IPA, Cambridge Bitter and East London's Foundation. Irish: Foreign Extra, Hop House 13, Kilkenny, Belhaven Black, Tullamore and Powers.
- Eastern European beer at single-bottle prices (Perła Export and Miodowa, Łomża Jasne, Budvar Dark, Zlatý Bažant, Švyturys, Kalnapilis, Utenos, Aldaris, Cēsu, Viru, Obolon Magnat, Karlovačko), and Polish vodka and its liqueurs at a UK Polish shop's prices: Żubrówka, Wyborowa, Luksusowa, Sobieski, Pan Tadeusz, Belvedere, Chopin, Krupnik, Żołądkowa Gorzka and Soplica.
- Strengths corrected where the brewer has changed them: Tyskie is 5.0% as brewed for the UK, and Ghost Ship is 4.1%.

- The catalogue prices a drink in your currency. A drink can carry prices from the market it's usually bought in, in that market's money, as well as in pounds; one that isn't priced in your currency is converted at a bundled snapshot of the ECB's reference rates, dated in `Rates.swift`, rather than shown in pounds with a euro sign. Setup offers every currency those rates cover. Drinks already copied in keep the price they were copied at.

- Regional cask ales: Harvey's (Sussex Best, Armada, Old Ale, Imperial Extra Double Stout), Young's, Wadworth, St Austell Proper Job, Spitfire, Boltmaker, Southwold Bitter, Hophead, Hook Norton, Theakston, Oakham, Butcombe, Otter, Exmoor, Castle Rock, Everards, Robinsons, Batemans, Purity, 61 Deep, Brakspear, Ringwood, Titanic Iceberg, Salopian Oracle, and from Scotland Bitter & Twisted, Deuchars, Dark Island, Jarl and Belhaven Best. Strengths are the breweries' current figures, several of which have recently been brewed down to 3.4% for the duty threshold, and a bottle that differs in strength from its cask is its own entry. No pub publishes a price for these by name, so pints take a cask tier by strength; bottles are single shop prices.

- Average week on Reports, and the four-week figure the goal screen offers as a starting point, leave out days nobody logged instead of counting them as dry. A week with two nights missing had read as a light week.
- An import that marks a day alcohol-free keeps any spend already set by hand for that day. It used to replace the whole day and lose it.
- Widgets and Shortcuts read the goal and the day's end hour when they run, not when their process started. A widget's process can outlive a change made in the app, and it went on drawing the old budget.
- A log that cannot be opened shows the reason instead of crashing on launch, and an intent fails with that error instead of taking the widget down with it.
- The budget line reads the same on both widgets and in Shortcuts ("2.5 of 4.5 left", "1.3 over 4.5"). The three copies of it had drifted apart.
- Catalogue prices are looked up by name and kind directly, not by scanning every brand for each size of each search result.

- A Sleep card on Reports shows each night by stage (deep, core, REM, awake) with the units drunk the evening before, and compares last night's time asleep and REM share with the week before. Alcohol suppresses REM most of all, so the share is the figure to watch. It has its own switch in Setup, separate from heart readings.
- Resting heart rate is labelled RHR.

- Heart rate while asleep on Weekly progress, each night against the evening before it. It's the average of the readings taken during sleep, awake spells left out, which answers for one night more directly than resting rate: a watch works that out over a whole day. Needs a watch that writes sleep and heart rate to Health; a Garmin does.

- Setup and the goal sheet are written in a plainer, more measured register. The medical guidance reads as guidance, and the app is clear that it helps you follow a plan rather than offering one.

- Heart readings go back as far as Health has them, not just to when the log started, so there's a before to compare with. Weeks and nights with no reading are crossed by a faint dashed line rather than left to restart the line cold; it joins what was measured and isn't a measurement itself. Where the last reading is older than the chart, the dash comes in from its left edge.

- The Day chart has the day before yesterday on it too, faintly, named by its weekday. One day against the one before is a coin toss; three in a row is a pattern.
- Units are on the left of every chart, so a chart carrying heart readings has somewhere else to put them: bpm and ms down the right. A week or a run of nights with a single reading shows as a dot, since there's no line to draw through one point.

- Two drinks logged in quick succession are two drinks in Health, not four. Each log rewrote its day in Health, and two rewrites running side by side both cleared the day before either saved, then each saved both drinks. Rewrites now queue.
- Drinks logged from the Home Screen widget reach Health. The widget logs in its own process, which has no Health entitlement, so the app now rewrites today and yesterday in Health whenever it comes to the foreground. An import reaches Health too, which it never did.
- Undo takes back the drink you logged last, not the one drunk last. Backdating one from the long-press sheet and then undoing it took the later drink instead.
- The Goal row in Setup gives a stepped taper's real pace, the rung its budget has reached, rather than the period field it never reads. The goal screen describes the rungs as they are (every four days above 25 u/day, every three above 15, then daily) instead of a weekly rung above 30 that doesn't exist. The Markdown export no longer describes the stepped taper as the rolling average it replaced, which mattered because an LLM takes that line at its word.

- Reports draw your heart against your drinking, read from Health, where a Garmin writes through Garmin Connect. Weekly progress puts each night's HRV and resting heart rate over the bar for the day before it, and says how last night compares with the week before, so one heavy evening has a number. Garmin doesn't write HRV to Health at all, so from a Garmin it's resting rate alone. Monthly progress carries the week's average HRV and resting heart rate, and the weekly bars carry each week's, since what a dry spell does only shows over weeks. A reading counts for the evening that caused it, not the date on it, and a night the watch was off is left out rather than drawn as a dip. Turn it on in Setup.

- Wetherspoon's drinks menu, in full. Ninety-eight drinks that weren't here: Ruddles and Worthington's, the craft cans, the farmhouse ciders, the named wines behind the grape varieties, the flavoured vodkas and shot liqueurs, the bombs and the pitcher cocktails. Prices are one pub's (The Watch House in Lewisham, read off the order-and-pay menu in September 2026) because Wetherspoon sets them per pub and a chain-wide price doesn't exist: the same Carling is £3.49 there and £2.99 in Wigan. A spirit's price is the measure with a mixer, since that's how the bar sells one; the units are the spirit's alone. Rotating guest ales aren't here, and neither is anything already in the catalogue under its own name at the same strength.

- Searching a drink gives you every size it comes in, not just the one you added it as. Naming a drink exactly and then having to long-press a pint of something else to find it, or take the bottle and change the size, was a detour for someone who had already named what they wanted. A size you've pinned keeps the price you pinned it at.

- The date on the charts is the day you get low enough to stop, not the day you get under a unit. A taper that takes a share off what's left never reaches nothing, so the old figure sat at the thin end of a curve nobody walks down a hundredth of a unit at a time: months of tail that meant nothing. Alcohol services put the point you can simply stop at around ten units a day, which is under the level NICE considers assisted withdrawal at, so that's the date now. It isn't a figure from the written guidance, and the code says so.

- A tap does one tile's worth of work rather than the whole app's. Every screen hung off the day totals, which change on every commit, and nothing downstream noticed when its own inputs hadn't: each chart was laid out again on every drink logged from any tab, every calendar cell re-evaluated, every entries query in the app re-fetched and re-delivered the same rows. Charts now sit on plain values and are only laid out when those change, calendar cells take the handful of numbers they show, and a query whose fetch comes back the same says nothing.
- The stepped taper is solved rather than walked. It was stepped forward a day at a time from the start date for every calendar cell, week and chart point that asked, so a year into a goal the Calendar and Reports each spent a tenth of a second on budget maths per commit, and twice that a year later. Within a rung the fall is geometric, so the day it reaches the next one is a logarithm; a test holds the solution to the walk for every baseline the picker allows, 900 days out. The scale test's goal is a year old now so it feels this; started today, the maths was free.
- Changing when the day ends re-days every entry off the main thread. It's the full rebuild, seconds on a long log, and it ran while the picker was still settling.
- Catalogue search folds names once rather than per keystroke per serve, and the long-press sheet looks brands up by kind instead of scanning the lot against every drink you own.
- Aldi's Anti-Establishment ales, five of them: the IPA, Hazy Daisy, Found Lager and the two Joiva fruit lagers.
- Aldi and Lidl's own labels: Galahad and Rheinbacher, Perlenbacher and the Hatherwood ales, Taurus cider, Highland Black and Glen Marnoch, Queen Margot, Greyson's and the Hortus gins, Rachmaninoff, the Old Hopking rums, Ballycastle, and a few of the wines. Priced as the shop sells them, since that's the only way they're sold; nowhere pours Old Hopking by the measure, so a shot of one prices off the bottle. Oliver Cromwell gin is here as Greyson's, which is what Aldi renamed it in 2025.

- The pace a stepped taper picks is a link now, and behind it is where that figure came from: the 10%-a-day ceiling and which guideline it's in, the boundaries at 25 and 15 and which of the two is ours, the levels NICE says to ask for help at, and links to both documents. It also says the thing the screen can't: a stepped taper always takes the quickest pace its level allows, so there's no way to make it slower. That is what Proportional is for.

- The preview marks where a stepped taper changes pace. It changes twice on the way down from 30 units a day, at 25 and at 15, but the first is a 29% steepening against the second's threefold one, so the curve alone reads as though only one thing happened. Now each change is a line on the chart saying what the pace becomes.

- The dynamic taper is a plan again, and is called Stepped. It used to take its cut off a rolling average of what had been drunk, which made it unpredictable in exactly the wrong direction: a quiet day dragged the average down and the next day's budget with it, by three quarters on the shortest setting, and the effective pace ran half again faster than the label. It reads nothing now. It starts at the quickest pace allowed for where the budget begins and quickens each time the budget crosses a threshold (every four days over 25 units, every three under that, every day under 15), so the curve is a run of progressively steeper eases rather than one shape. There is nothing to set: the pace is whatever the ladder gives.
- That ladder is the same list the picker offers, so the automatic pace can never be gentler than the quickest you could have chosen by hand at the same level. Which means the picker narrows in the same three steps, and the middle one is ours rather than the guidance's: NICE considers assisted withdrawal over 15 units a day, and running at the outright ceiling unsupervised while still drinking that much isn't what the ceiling was written for.
- Each taper says in a line what it does, under the choice rather than three paragraphs below it, and the preview draws every day instead of every third; sampling past a corner rounded it off into something that looked like a mistake.

- The two-units-a-day limit is gone, and ten per cent a day does the work instead. Two units began life as the top of the linear picker and got promoted to a general safety rule, which it never was. The guidance gives one rate only. Nothing is lost by dropping it: a share is self-limiting, so a proportional taper is inside the ceiling whatever it's set to, and a linear one is filtered to the amounts that open inside it. That filter now applies wherever the taper starts from rather than only above 15 units a day.
- Following your own drinking isn't offered over 30 units a day. Its cut comes off a lagging average, so one quiet day after a heavy week drags the next day's budget down with it, by three quarters on a one-day window, which nobody chose and the guidance wouldn't allow. That's a fair trade for never having a schedule to fall behind, where the pace isn't the risk. Above the level NICE sends people to inpatient care, it isn't.
- The first step it takes is reported correctly for that taper too. It takes the whole period's cut off the average on day one rather than a day's worth, so a plan set to 10% every four days opens by taking 10%, and the screen was quoting a quarter of that.

- Raise where a taper starts from and it moves to the next pace still open to it, rather than sitting on one that's no longer there. It steps to the quickest that's left rather than all the way to the gentlest, so putting the starting figure up costs as little pace as it has to.
- That happens when you let go of the field, not as you type it. Halfway through typing 30 the number is 3, and a screen that re-plans on every keystroke fights whoever is typing. The chips still grey and ungrey live, because watching the choices narrow is the point; it's only the choice itself that waits.

- Editing where a taper starts from changes what it can do, which it didn't before. The pace options were gated on what you'd been drinking lately whatever the plan said, so setting the baseline to twenty did nothing at all, but a scheduled taper counts down from its baseline, and that's what decides the size of its steps. Drinking lately is still what the NICE thresholds read, since those are about you rather than the plan.
- A pace that isn't on offer stays on the row, greyed, rather than vanishing. A gap reads as a missing feature and leaves no way to tell what used to be there.
- "Use my last 4 weeks" rounds to the nearest unit a day. It was handing over 30.486.

- No taper starts by taking more than two units a day off, and where that rules one out the screen says so. The 25-a-day rule left two gaps: a tenth of twenty-four units is 2.4 gone overnight and sat under the threshold, while a tenth every four days is 2.08 at eighty a day and sat above it. Both are closed by the same rule, applied the way the guidance applies its own: by withholding the pace rather than bending the curve. Whatever the drinking, some pace is always on offer; at eighty a day it's the weekly one.
- The goal screen says what the taper takes off on its first morning, in units. That's the figure a percentage hides, and the one that moves with how much is being drunk: ten per cent is ten per cent, but a tenth of sixty units is six of them.

- The goal screen says what to do when it goes wrong, which is the one thing a plan can't help with. A fit, seeing or hearing things that aren't there, confusion or unsteadiness on your feet: these are the signs the guidance says to call an ambulance for, and it says so plainly rather than treating them as a reason to taper more slowly. Taken from the DHSC's UK clinical guidelines for alcohol treatment, chapter 8, step 3.
- And it says what the feature is for: cutting down gradually, when that's already the right approach for you. Whether it is, and how fast, is a question for a GP or an alcohol service. The guidance treats a reduction plan as something decided on for a particular person by someone who has met them, and a screen that quietly skips that step is claiming more than it can.

- What's on offer depends on what's being drunk. Over 25 units a day the quicker two periods aren't there: the guidance names that figure and says no faster than 10% every four days, so that's where the offer starts for anyone above it. Under it, all four stand.
- A linear taper's amounts are withheld the other way round, which is the less obvious hole of the two. A share is self-limiting (ten per cent is ten per cent of whatever you drink, so no period can breach the ceiling), but a fixed number of units isn't. Two a day off a twenty-a-day budget is exactly the ceiling, and off anything less it's over. So above 15 units a day the amounts offered are the ones that start inside it, and spreading the same two units over four days brings them back. Below 15 they all stand: that's where NICE puts assisted withdrawal, and milder dependence than that it calls no case for it, so a rate limit meant for withdrawal has nothing there to bite on. The same now goes for the warning that a linear taper sharpens as it falls.
- Both are drawn from what has been logged rather than a baseline typed in, which is the same drinking diary the guidance opens with.

- The pace limits now come from somewhere, and the app says where. Ten per cent a day is the ceiling in the DHSC's UK clinical guidelines for alcohol treatment, chapter 8, published November 2025, the first national guideline to put a number on reducing without medication. Before that the figure had no citable source at all: it traces to an uncited harm-reduction leaflet from a homelessness charity, copied trust to trust into NHS patient handouts. The guidance calls its own number clinical consensus rather than trial evidence, and the protocol around it assumes a clinician judged the person suitable and reviews them as they go.
- Two thresholds where the answer stops being a slower plan. Over 15 units a day NICE CG115 says to consider medically assisted withdrawal; over 30 it points to inpatient or residential care rather than cutting down alone, and the screen says so and suggests talking to a GP or an alcohol service first. Over 25 a day the DHSC guidance suggests cutting every four days rather than every day, which is what a new goal already does.
- A note on the Setup screen that the app doesn't recommend a plan, it counts the one you set; that cutting down is safest with medical guidance; and that stopping suddenly when you're dependent can be dangerous. The guidance these limits come from assumes supervision an app can't provide, and shouldn't be presented as though it doesn't.

- The taper's pace is one choice instead of two. The cut is fixed at 10% and how often it lands is the whole of it: every day, three days, four days or week, which runs from 10% a day down to 1.5%. A menu of shares couldn't promise what this can: −50% is fine over a week and 20% a day over three, so the safe pairings had to be worked out per period and the unsafe ones withheld. Periods longer than a week are gone, being no use to anyone tapering. A goal saved under the old picker keeps its pace rather than its numbers: 25% a week was 4% a day and becomes 10% every three days, which is 3.45%.
- A new goal starts at 10% every four days, about 2.6% a day. The fastest rate that isn't unsafe is not the same as the one to start somebody on.
- A linear taper takes 0.5, 1, 1.5 or 2 units a day off the budget, and no more. Two a day every day empties a heavy drinker's budget inside a fortnight.

- The linear taper's warning stays quiet where it would contradict the guideline. The 10%-a-day limit exists because of withdrawal from heavy drinking, so it stops meaning anything as the budget nears the recommended level; cutting from a unit and a half a day to none carries no risk, and a red warning about it sat directly above the line recommending two a day. It's now only raised where the taper sharpens while there's still enough drinking for it to matter, and it says the cut is more than a tenth of what remains rather than anything about how much that is.
- A third taper: linear. Proportional and dynamic both take a share off, which falls fast at the top, eases as it goes and never reaches nothing. Linear takes the same number of units off every period, so it lands on nothing on a day you can name, and the projection will name it. The cost is the mirror of the benefit: a fixed amount is a growing share of a shrinking budget, so where a proportional taper gets gentler a linear one gets sharper, and the editor says at which level it passes 10% a day rather than pretending the answer is yes or no. It's a level, not a verdict.
- The goal now survives a field being added to it. Every field decodes as optional with its default behind it, because the synthesised version threw on a key that didn't exist yet and the settings read it with `try?`, so shipping one new field would have quietly reset a taper somebody was part-way through. An older goal's dynamic-or-not flag becomes the matching taper.

- A new goal starts at 10% a day down to nothing, rather than 10% a week down to the guideline. Ten a day is the fastest taper that isn't faster than is safe, and someone opening that screen is likelier to be heading for none than for fourteen a week, and a floor you didn't ask for is a floor that stops the budget coming down. Nothing has no date to reach, so the projection shows the day it drops under a unit instead, which is the one worth knowing. Goals already set are untouched.

- A daily taper is offered gentler cuts than a longer one: 2, 5 or 10% rather than the 10, 25, 33 and 50% that made sense over a week. The same four were offered whatever the period, so "−50%" with "day" selected meant halving your drinking every day: four times the rate the same screen warns is a withdrawal risk, two lines further down. −50% over a week is 9% a day and inside the limit; over a day it is not. Every pairing the picker now offers is under it, which a test holds to. Changing the period moves the chosen cut to the nearest that period still offers.

- A drink's price is no longer stretched to fit another size. The price it carries belongs to the size it was added in; another size is another product at another price, so that one gets looked up instead. Asahi is £7.40 a pint and £1.63 for the 330 ml bottle (a fifth of the liquid, nowhere near four-tenths of the price), so a bottle logged against an adopted pint had been coming out at £4.30. That holds even where you've priced a drink yourself: your figure is for your size, and the catalogue answers for the rest. Only a drink of your own invention still scales, there being nothing to look up. A size nobody lists scales from the nearest serve of the same kind rather than from whatever the brand was listed in first, so a 440 ml bottle comes from the 330 rather than from a pint.

- Each drink on the Day screen says what it cost, beside the time it was drunk, so a round reads as both at a glance and an expensive night shows you where it went. A drink with no price says nothing rather than £0.00, which reads as free rather than unpriced.
- The week-average line is smoothed far harder, and differently. It was a three-hour blur of the curve itself, which left one heavy night standing as a near-vertical wall between six and nine. Blurring a running total can only drag its ends inwards, though, so instead the drinks get spread out and added back up: each one smeared over a few hours, then scaled so the total it finishes on is the one it started with. The sharpest quarter-hour is nine times flatter and the line still starts at nothing, only rises, and ends on the week's mean exactly.

- The budget line stops kinking at today. Every day's point sat at its own noon except today's, which was moved onto the "now" rule to meet it, so the segment before today stretched to thirty-odd hours and the one after squashed to a dozen, while both still carried exactly one day of the cut. At half nine at night that halved the slope going in and doubled it coming out, from a taper that is a smooth curve. Today's point goes back to noon with the rest, and the rule is met by a point interpolated along the line, where the line already was.

- Long drink names shrink to fit the tile before they give up, and give up in the middle rather than the end. Naming a beer after its brewery means the half that tells two beers apart is the half at the back: six Westons ciders all read "Henry Westons Vi…" and could not be told apart at all. A seventh of the catalogue is over twenty-two characters now, so this was most of a brewery's range at a time.

- Cocktails, with the strength worked out from the measures rather than guessed at: alcohol in the glass over liquid in the glass, ice melt included. The IBA's Unforgettables and Contemporary Classics, plus the ones British bars pour that the IBA ignores: Passionfruit Martini, White Russian, Woo Woo, Snowball, Hugo and Limoncello spritzes, Snakebite, and the shots. The spread is the point: a Zombie is five units and a Bellini is under one, so a flat guess at "a cocktail" would be wrong at both ends by a factor of five. Glass volumes are a bartender's estimate of the pour as drunk, because nobody publishes dilution figures per drink. A tenner each, which is roughly London and exactly nowhere; the shots and the Snakebite aren't, because they never were.
- An absinthe rinse is poured away but about 2 ml of 68% stays on the glass, which is a seventh of a unit the Sazerac and Remember the Maine were both getting for free.
- Six cocktails that were already here disagreed with their own recipe and have been recomputed. The Daiquiri was out by nearly half (2.4 units where one 60 ml rum makes 2.25), and the Old Fashioned was set stronger than 45 ml of bourbon can make it. The Negroni was right all along. The Espresso Martini and the Porn Star were both under, the latter because its Champagne side shot wasn't being counted at all.

- Craft beers carry a pint as well as a can, 134 of them, because that's how most of them get drunk. Pub draught is priced by tier rather than by brand and pubs barely publish it, so these are banded by strength off the pints that are published: Camden Pale at £6.30, Hepcat and Gamma Ray at £6.90, Camden Hells and Punk IPA at £7.05, Elvis Juice at £7.50. Your pub will be a pound either way; it's a starting price, and the drink becomes yours the moment you log it. Seasonals, sours and the big double IPAs are left as cans, because a third is what they're poured in.

- London's breweries, as comprehensively as they can be got: the Kernel, Drop Project, Bianca Road, Partizan, Small Beer and the rest of Anspach & Hobday; Sambrook's, Mondo, Belleville, Wimbledon and the rest of Brixton; Two Tribes, Jubel and Hiver; Camden's stout and Week Nite, Orbit's core, Portobello, Fuller's porter. Plus the out-of-town craft that's on every London tap: Verdant, Lost & Grounded, Burning Sky, Wiper and True, Left Handed Giant, Vocation, Cloudwater, Thornbridge, Arbor, Duration, Donzoko and the rest.
- Big Smoke and Belleville, once their own shops gave up the numbers a listing page wouldn't: Big Smoke sell by the six and nothing smaller, and Belleville's Patriot and Savannah Sour are 440 ml cans rather than the 330s they were first read as: a third of a unit each way.
- East London and the rest: Hackney Church, Crate, 40FT, Wild Card, Hammerton, Bohem, Signature Brew's Backstage, Beavertown's Bloody 'Ell and Nanobot, Meantime's Anytime IPA. Nanobot is Beavertown's low-alcohol beer but 2.8% is still drink; the 0.3% Lazer Crush isn't, so it stays out.
- Fifteen breweries were checked and left out because they're dead, which is most of what this exercise turned up. Brew By Numbers was shuttered by the firm that bought it out of administration. Weird Beard has been in liquidation since 2022 and dissolves next month, its website still looking perfectly alive. Kew Brewery, Canopy, By The Horns, Three Sods, Rocky Head, Hop Stuff, Ealing, Boxcar, One Mile End, Solvay Society and Beerblefish are all gone too, and London Fields Brewery is Saint Monday now, brewing different beer in the same arch. Partizan is here but its Bermondsey company is in liquidation; the brand moved to Leicestershire with its founder. Redemption is in administration with no buyer, so it waits.
- Camden Stout is 4%, dialled back from 4.4%. Arbor sell in imperial pint cans rather than 440s, which is why they look dear. The Kernel brew to a style and not to a number, so their strengths move with the hop and the figures here are current rather than fixed. Every alcohol-free line found along the way stayed out (Brixton's Switch, Hammerton's Zed, Drop Project's Down Shift, Gipsy Hill's HepcAF, Toast's 0.5% lager, Brew York's NA range and Cloudwater's Fresh) because a 0.5% can logged as a beer is units you didn't drink.

- South London gets its breweries: Gipsy Hill's core and current seasonals, Brockley's four, and Deya's core range from Cheltenham. Two things worth knowing rather than guessing at. Gipsy Hill's Trail is a full-strength 4% pale despite the eco-branding; HepcAF is the alcohol-free one, and it isn't here, because a 0.5% can logged as a beer is units you didn't drink. And Brockley has shrunk: brewing left Harcourt Road in 2024 and their shop is down to Pale Ale, Lager, Session IPA and Hilly Fields, so the porter and the bitter aren't here either. Bandit is 3.4% on the brewery's page and 3.8% at two shops; it's in at 3.4%, the duty band breweries brew down to on purpose.

- The Day screen's week-average line is rolled flat over three hours. It's the mean of seven running totals, so every drink in the whole week put a seventh-of-a-drink step in it and it read as a staircase, but the line is there to say where a usual day has you by now, not which nights had a round at nine. Smoothing a running total is only safe if it still only rises and still ends on the week's mean, so it holds its ends by repeating the first and last sample, and a test says so.

- The progress bars take their colour from the same scale the calendar tiles do (teal inside that day's budget, amber just over, sliding to red the further past it goes), so a day is the same colour wherever you meet it. The legend's swatch carries the whole scale rather than claiming one colour.

- The budget line is smooth again on a scheduled taper. It was still being run through the trailing mean that used to match the drink line's smoothing, which did two things to it: lifted the whole line by about a day's worth of the cut, and flattened its first few days, where the window had fewer days to average and every missing one biased the mean upward. A scheduled taper is an exponential and was smooth before the chart touched it. A dynamic taper still steps, because it follows what you actually drank and that steps.

- The Westons range, and a reformulation worth knowing about: "perry" went in February 2024, so Henry Westons Country Perry is Vintage Pear now and 6% where it was 7.4%. Adds Cloudy Vintage at 7.3%, the 1880 Vintage, Organic Medium Dry, Wyld Wood Organic and Stowford Press Mixed Berries, and puts a pint price on the Vintage, which plenty of London pubs pour. Old Rosie stays at 6.8%; it came down from 7.3% in 2019 and has been there since. Marcle Hill is gone from Westons' own portfolio, and Henry Westons Raspberry appears never to have existed.

- The progress charts draw what was drunk as bars, one per day. They were a line, and the line was a trailing mean (three days on the weekly chart, seven on the monthly), so a day you drank 16 units could sit at 25, carrying the days either side of it. Worse, today was the one point that wasn't averaged, so it plunged away from a line still dragging Wednesday behind it. A day's drinking is a quantity, not a trend: it gets a bar, at its own height, over its own day. Today's is faded, because the day isn't finished. The budget and the plan stay lines, which is what they are.

- The catalogue learns what people drink when drinking is the problem. Super-strength lager and white cider as they're sold as singles in corner shops (Special Brew, Tennent's Super, Skol Super, Kestrel, K Cider, Frosty Jack's), plus tonic wine, MD 20/20, QC and the overproof rums, Wray & Nephew at 63% down to the 84.5% Sunset. Strengths are the current UK label, not the historic one: most of this was cut to 7.5% in the mid-2010s, and only Kestrel and Karpackie Super Mocne are still brewed above the 8.5% line the 2023 duty reform drew. Bacardi 151 has been dead since 2016 and Night Train and Thunderbird aren't on UK shelves, so none of them are here. A 2.5 litre bottle of white cider is 18 units, and the pint is what gets poured, so it's priced both ways.
- Belgian and Bavarian, which needed two different conventions. Bavaria is a half-litre bottle off a UK shelf and prices cleanly: Augustiner, Weihenstephaner, Schneider Weisse, Salvator, Celebrator, Schlenkerla's smoked Märzen. Belgium doesn't, so the forty abbey, Trappist and Flemish beers are priced as a bar pours them instead. Two London venues publish a Belgian bottle list, The Porterhouse in Covent Garden and The Dovetail in Clerkenwell, and they disagree by up to 90p on the same bottle, the tourist end against the specialist end, so a beer on both menus is priced between them and a beer on neither takes its strength's price from them. A bar charges about £4 a bottle over retail, which is why the shop price would have been the wrong number. They run from Fruli at 4.1% to Bush Ambrée at 12%, a third of a bottle of wine in a third of a litre.
- The figures that rested on a multipack divided by twelve have been checked against what a shop charges for one, and a dozen moved: Karpackie and Okocim Mocne were both overpriced, Ciucaș's small bottle underpriced, Maisel's Weisse out by 15%. Two strength disputes are settled at the source: Okocim Jasne is 5.2% per Carlsberg's own page, Tegernseer 4.8% per the brewery's, and Northern Monk say Faith is 5.0% whatever the shops list. Special Brew turns out not to be two beers after all: the 440 is 7.5% like the 500. Warka Strong and Kasztelan stay disputed, because the UK trade itself can't agree.
- Wolfpack's strength took three sources to settle, and the answer explains the disagreement: the lager is 5%, and the 4.2% figure that floats around belongs to Alpha Stout, a different beer in the same range. Its pilsner is 4.4%. Both are poured, not packaged, so both are priced by the pint.
- London craft by the can: Meantime, Camden, Brixton, Brick, Villages, Howling Hops, Anspach & Hobday, Pressure Drop, Signature Brew, Orbit, plus the northerners on every London tap: Deya, Cloudwater, Northern Monk, Track, Siren. No pint prices, because almost none of those pub menus are published; a pint falls back to the can's rate by volume rather than to a made-up bar figure. Fourpure, Magic Rock and Brick aren't here: all three died in the craft shakeout, Fourpure's brewing having moved to Magic Rock shortly before Magic Rock closed too, and Brick dissolved in June 2025.
- Polish, Czech, Baltic and Balkan lager, thirty-eight of them, from Tyskie and Żywiec to Timișoreana and Nikšićko. "Mocne" is the strong version of a beer and gets its own entry, because Perła Chmielowa is 6% and Perła Mocna 7.1% and logging one as the other costs you most of a unit. No Russian beer: the UK bans importing it, so anything still listed is old stock. Ukrainian is a different matter: Chernigivske is in Asda at a pound a can, imported by AB InBev as a relief line.

- The day's summary bar keeps its shape when there's nothing logged. The bar was padded around the 44pt tap target the Undo icon carries, so the "Alcohol-free" and text "Undo" buttons, which carry no such target, sat squashed against the capsule's edge and shrank it. The capsule is shorter than the tab bar below it now, rather than matching it and reading as a second one; the Undo target is still 44pt, spilling into the bar's padding instead of setting its height.
- Today's stretch of the progress line is dashed, like the plan ahead of it: the day isn't finished, so neither is the line. The "now" markers are grey rather than amber, so they read as where you are rather than another series; Charts resolves a hierarchical `.secondary` against its own palette, which is why they came out amber while asking to be neutral.
- Progress charts line up with "now": the trend, the budget and the plan all meet the dashed line, and today's point is what's logged so far rather than a mean carrying yesterday into it, so the line runs into the dot marking the day instead of floating above it.
- Catalogue prices are looked up rather than reasoned out: all but five of its 481 serves now come off a shop shelf or a bar menu. The estimates they replace were out by more than double in both directions: a can of Carlsberg was £2.10 and is £0.74, a bottle of English sparkling was £9.50 and is £30, a Chablis £9.50 and is £16. Two kinds of figure still aren't lookups, and the file says which and why: pubs price draught and by-the-glass by tier rather than by brand, and mainstream lager and cider aren't sold as single cans here at all, only multipacks, so those carry the multipack's unit rate. The five nothing could be found for kept their estimate, as did six 330 ml import bottles whose only real price was for a 620-650 ml one (a big bottle's price on a small bottle's label is further from the truth than the estimate), which instead take the £1.75 the bottles either side of them go for.
- Sixteen serves were sizes Britain doesn't sell. Aspall has no 440 ml can and Pravha none either, Hooch is 440 ml rather than 500, Sierra Nevada comes in 350 and 355 ml rather than 330 and 440, Lagunitas is a 355 ml bottle, Bulmers' 568 is a 500, and San Miguel, Cobra and Kingfisher's big bottles are 620, 620 and 650 rather than a uniform 660. Each now names the format actually on the shelf, at its real price.
- Eleven wines worth the name: Pétrus, Romanée-Conti, Margaux, Lafite, Opus One, Grange, Sassicaia, Tignanello, Puligny-Montrachet, Cloudy Bay and Armand de Brignac. Each is named for the vintage it's priced at, because strength and price both move year to year and an unvintaged name is two different wines wearing one price. Dom Pérignon and Cristal are vintage-declared too, and Krug carries its édition; the rest of the champagne is non-vintage by design and stays yearless. The Heidsieck 1907 salvaged off the Jönköping stays out: a real auction price exists, but no source anywhere states its strength, and a guessed ABV is a guessed unit count.
- The bottles nobody logs twice were the furthest out of all: Château d'Yquem 1811 is £75,000 rather than £100,000, Penfolds Grange 1951 £84,750 rather than £12,000, Dom Pérignon P3 1971 £37,620 rather than £2,500. The Åland Veuve Clicquot listed £20,000 for a glass, which was a bottle price under a glass's label; the bottle is £26,700 and the glass a sixth of it.
- Setup › Drinks keeps "Yours" for the drinks that are: brands copied in from the catalogue and left as they came sit under their own heading, rather than filling the list every time you log a new one. Change a brand's name, kind or strength and it moves up.
- Drinks added before the catalogue carried prices are priced now, rather than staying at £0.00 and logging as free ever after. A brand takes its own price, a generic its starting one, and a price you set yourself is left alone. Setup › Reset prices to the catalogue does it on demand, for prices that have drifted. Entries already logged keep what they cost at the time, which was the one figure that was true.
- The long-press sheet sets a price, under the size that determines it. It starts at what that drink in that size usually costs (pinned price, the drink's own, or the catalogue's for a brand you haven't adopted) and follows along when you pick a different drink or size, rather than leaving the last one's figure sitting there. Logging a round at what you actually paid no longer means editing the entry afterwards.
- The gap under the sheet's search field is gone; a headerless first section was opening a hand's width of nothing.
- The Day screen's chart is rounded rather than sliced off at the top. The totals above it float with no background, which left the chart as the second row of a section and square across the top.
- Widgets can see your settings. They read their own process's defaults, which are empty, so a goal you'd set was invisible to them: the Lock Screen ring had no budget to fill and sat there looking broken. Settings move into the app group with the log, carried across on first launch. The ring also draws as a proper capacity ring now, and with no goal set it steps aside for the number rather than filling against a guideline you never chose, which pinned it full for the evening after two units.
- Widget tiles say the size, not just the name and the units. A can and a bottle of the same beer differ by a unit, so a tile that named neither was hiding half of what it was about to log. Long names wrap to two lines rather than being squeezed into one.
- A drink logged from a widget shows up when you next open the app, rather than waiting for you to change something else first. Screens watch for writes made through the app's own connection, and a widget is another process, so coming back to the foreground now tells them to look again.
- A Home Screen widget whose tiles log a drink without opening anything (your usuals in the Log grid's own order) beside today's units, what's left of the budget and the budget draining through the day. The medium size carries four tiles; the small one is the day alone. The day's line stops at now rather than running flat to midnight, which would read as an evening that went well before it had happened.
- Drinks and calories can be copied into Apple Health as they're logged, converted to the standard drinks Health counts: 17.7 ml of alcohol against a UK unit's 10, so handing over units would have overstated every reading by three quarters. A changed day is rewritten whole rather than patched, so an edit, an undo or a corrected strength moves with it; turning it off takes GrogLog's entries back out.
- A Lock Screen widget: today's units against the day's budget, and a tap that lands on the Log grid, two taps to a logged drink from a locked phone. Circular, rectangular and inline. The log moves into the app group to get there, since a widget is a separate process; an existing log is carried across on first launch.
- Logging is an App Intent, so Shortcuts and the Action Button (and a widget button next) write through the same `Logbook` transaction a tap on the grid does. Marking today alcohol-free is one too, and refuses on a day that already has drinks rather than leaving a mark that the next retotal would clear.
- A day's spend can be set by hand, for a night you know the damage but not each round. It stands in for the drinks' prices in the day, Reports and exports until cleared, when it falls back to what they add up to. Units and calories are untouched.
- Catalogue drinks arrive with a price instead of £0.00. Adopting one used to create a drink with no price at all, so anything picked from the catalogue logged as free and the spend charts quietly read zero, worse than the generic it replaced. Every serve now carries its own price rather than one per brand scaled by volume, because a pint and its supermarket can differ by more than double per millilitre. A pint, a glass or a measure is priced as a London bar; a can or a bottle as a supermarket. The on-trade/off-trade split is a fudge until #10 lands.
- The silly end of the cellar: nine champagnes from Moët to Cristal, and a few bottles nobody logs twice: Dom Pérignon P3 1971, Château d'Yquem 1811, Mouton Rothschild 1945, Penfolds Grange 1951, Screaming Eagle 1992, and the Veuve Clicquot salvaged off Åland, which fermented cool and slow on the seabed and measured 9%.
- The long-press sheet puts size, how many and when first: with 200-odd brands below, they were a long scroll away.
- Number pads get a Done button. Units, strength, goal amounts and price had no way to put the keyboard away.
- The day rollover holds on the nights the clocks change: for an hour each changeover, a drink could land on the wrong side of "day ends at".
- Hiding a drink takes it off the Log grid and out of search, not just the long-press sheet. It still shows on a day it was had.
- The goal is edited as a draft, saved on Done and discarded on Cancel, from one sheet everywhere. Setup shows a summary row rather than the editor inline, where every keystroke was written straight to settings.
- Marking a day dry buzzes; un-marking it no longer does.
- Log tiles are buttons to VoiceOver, with the long-press sheet as an "Options" action.
- The UK catalogue goes from about 90 brands to about 220, and every strength is now the current UK label figure rather than one written from memory. Corrections worth knowing: Carling is 4% (not 3.7%), Carlsberg 3.4%, Kronenbourg 1664 4.6%, Grolsch 3.4%, Tanqueray 41.3%, Malibu 18%, Pimm's 22%. A brand brewed at two strengths is now two entries (`Fuller's London Pride` at 4.1% and `Fuller's London Pride (bottle)` at 4.7%), so a bottle of ale doesn't quietly log as its cask figure.
- Reports leads with Weekly progress and Monthly progress, the same chart over different spans, both scrollable and pinchable, with today banded.
- This week joins This month: the running total by drink time against the last three weeks and the week's budget.
- The Day chart compares against the week before rather than the month.
- Logging a drink plays a pour: the tile squishes, the glass fills (head and all), "+units" floats up and the count pops.
- Storage moved from SwiftData to SQLite (GRDB). Every change is a single transaction and screens update the moment it commits, with no lag after a burst of logging. Three years at 20 drinks a day imports in about 1.5 s; a tap takes about 1 ms.
- Restoring a backup onto a fresh install matches drinks by name and type, so the built-in generics aren't doubled.
- Stays fast with years of history: screens read per-day totals and fetch individual drinks only for the days shown; every change recomputes just the days it touches. Drinking days are fixed when logged, so timezone changes don't move them.
- Debug builds get a Demo mode that swaps in sample data without touching your log.
- Drinks are now separate from sizes: one Staropramen covers the 440 can and the 660 bottle. Log tiles and entries are a drink + size + price; sizes are limited to what suits the type. Existing data was folded in place (brands saved at several sizes became one drink; the per-size generics became Beer, Cider, … at Drinkaware's standard strengths).
- Long-press lists one row per drink of the same type, with a size override and a star to pin that drink + size to the grid. Spirits come as 25 ml or 35 ml singles or a 70 cl bottle.
- Logged drinks reference their drink instead of copying it: edits to name, type or strength apply to everything logged as it, while each entry keeps its own time, size and price. "Save as new drink" for when the drink itself changed; drinks with history can only be hidden.
- The Log grid shows anything logged that day as well as generics and favourites. A tap no longer re-sorts it under your thumb; a drink picked from the long-press sheet or search jumps to the front.
- Price entry fixed: typing 1, 5, 0 reads £0.01, £0.15, £1.50.
- Reports opens with **Monthly progress**: what you drank and your budget as 7-day rolling averages over four weeks, with the taper ahead.
- Dynamic budgets look back past gaps to the last logged day (up to four weeks) and show no budget rather than inventing one when there's no history.

- Budget modes are now scheduled or **dynamic tapering**: each day's budget is the cut applied to your average over the chosen period (yesterday, last week, …), so falling behind never demands a sudden drop.
- Projected dates for reaching your target and for dropping under 1 unit a day, in the goal editor, Reports and the Markdown export.
- Prices are typed like a banking app (1-6-0 → £1.60). Editors work on a local draft saved on Done, so typing no longer lags; Cancel now discards.
- Can, bottle and wine-bottle icons are drawn to size; generic "Big can/bottle" tiles are just "Can/Bottle of beer".
- App icon.

- First version: one-tap logging with generics, favourites and a UK brand catalogue; bare "Units" entries; calendar that separates dry from unlogged days; running-total day chart against yesterday and the month's average; tapering budget that works from recent drinking ("from today") or a fixed schedule, with withdrawal-safety warnings; monthly progress, month-vs-month and weekly reports; Markdown and JSON export; lenient JSON import for other apps' data.
