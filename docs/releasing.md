# Releasing

Every push to `main` that changes something the iOS app is built from, and whose run passes `Checks`, is archived,
signed and uploaded to App Store Connect by `.github/workflows/testflight.yml`, which `ci-cd.yml` calls, and appears in
TestFlight once Apple has processed it. The app's tests run first, on `main` alone: the
macOS runners are shared with every other repository on the account, so a pull request takes none. The paths the iOS app
is built from are the `apple` list in the workflow's `changes` job. `gh workflow run testflight.yml` uploads `main` again without a new commit. The listing and review submission
are driven from the terminal by `mise run store` (`mise run store <command>`), so the App Store Connect website is
needed only for what Apple offers no API for.

Signing is Xcode's cloud-managed kind, authenticated with an App Store Connect API key, so no provisioning profile is
kept anywhere. Archiving also needs an Apple Development identity, which a runner lacks; without one Xcode has Apple
issue a new certificate on every run until the account reaches its limit. CI therefore imports one stored certificate,
shared with koan's CI. `mise run testflight` runs the same on a laptop given the same environment.

## Setting it up

Once, in App Store Connect and GitHub:

1. **App record.** App Store Connect › Apps › + › New App: iOS, name GrogLog, bundle ID `cc.blit.groglog`, SKU
   anything. The widgets' bundle ID, `cc.blit.groglog.widgets`, is registered automatically on the first upload.
2. **API key.** Users and Access › Integrations › App Store Connect API › Team Keys › +, with the **Admin** role:
   cloud-managed signing has to create certificates and profiles, which lesser roles can't. Download the `.p8` (it can
   only be downloaded once) and note the Key ID and the Issuer ID shown above the list.
3. **GitHub**, in the repository's Settings › Secrets and variables › Actions:
   - variable `APPLE_TEAM_ID`: the team ID from developer.apple.com › Account › Membership details
   - secret `ASC_KEY_ID`, secret `ASC_ISSUER_ID`
   - secret `ASC_KEY`: the whole contents of the `.p8` file
   - secret `IOS_CERTIFICATE_P12`: the base64 of the `.p12` in 1Password's "Apple Development certificate for CI
     (.p12)", and secret `IOS_CERTIFICATE_PASSWORD` from "Apple Development certificate for CI (password)"

Until `APPLE_TEAM_ID` and `ASC_KEY` are set, the upload is skipped with a notice.

An internal TestFlight group with access to all builds hands each processed upload to its testers without anyone
having to add it; internal testers must be App Store Connect users.

Each CI build's What to Test is `mise run changelog --notes`, the shared task from repo-tools: the unreleased entries
since the latest release, or that release's own when nothing is unreleased, so a release's build shows the
release, and `No changes for testers since X.` when only internal entries are. `mise run store whats-new BUILD` sets it
by hand, from the checkout's changelog whichever build it names.

Outside testers join through the public group's link, https://testflight.apple.com/join/GKQQyk7P. A release's
build is added to that group and submitted for Apple's beta review by the same workflow, which fails if it cannot;
builds from other pushes stay with the internal group. `gh workflow run testflight.yml -f public=true` uploads `main`
for both, and `mise run store whats-new BUILD --public` hands on a build already uploaded.

## Releasing a version

Every change adds a fragment under `changelog.d/unreleased/` (see `changelog.d/README.md`); CHANGELOG.md is generated
from them, by the release PR alone, and never edited by hand. TestFlight's What to Test and Play's release notes are
assembled from the fragments, so they are current before a release is cut.

1. `mise run release patch|minor|major` (or an exact version) branches from `main`, raises `MARKETING_VERSION` in `project.yml`,
   turns the unreleased fragments into that version with `mise run changelog --release`, and opens the release PR with the
   changelog section as its body; `gh workflow run release.yml` does the same from CI. Merging it uploads the builds
   and publishes the GitHub release, and so its tag, with the APK attached (see below). If the release fails,
   `gh workflow run ci-cd.yml` on `main` makes it, as long as the version has no release yet.
2. For an update, add a `## What's new` section to [app-store.md](app-store.md). Apple requires release notes on every
   version after the first and refuses them on the first.
3. `mise run store listing` pushes app-store.md to the listing, creating the version in App Store Connect if needed.
   `mise run store screenshots` retakes the screenshots and replaces the listing's set, when the app has changed visibly.
4. `mise run store submit` attaches the newest processed build of that version and submits it for review. An approved
   version is released straight away.

To replace the build of a version already waiting for review, `mise run store withdraw` takes it out of review once the
new build has processed; `mise run store submit` then attaches that build and sends it again. Review starts over.

When App Review asks for more information, answer in the Review notes section of app-store.md, which `mise run store
listing` sends, and attach anything else, such as a screen recording, with `mise run store review-attachment FILE`.
The recording App Review asked for with 1.1.0, starting from launch and covering the main flow, is kept outside the
repository at `~/Documents/GrogLog/app-review-recording-1.1.0-build-1025.mp4`; re-record it when the app changes visibly.

`mise run store` on its own shows the versions, recent builds and review state.

The script reads the API key from `~/.appstoreconnect/private_keys/AuthKey_<ASC_KEY_ID>.p8`; the key and issuer IDs
are in `mise.toml`. App Privacy, the EU trader declaration and agreements have no API and are set on the website, once.

## Build numbers

A CI build's number is 1000 plus the time of the upload in seconds, so it always rises, whichever workflow runs it, and
can never collide with one uploaded by hand. The version shown in the App Store is `MARKETING_VERSION` in `project.yml`; raise it for each release.

## Screenshots

`mise run store-screenshots <dir>` takes the 6.9-inch set App Store Connect requires, from the demo data with
Apple's standard status bar. The website uses the same images, in both appearances (`light` and `dark`, the script's second argument), so re-run it for each and copy them into `site/public/screens`
when the app changes visibly. Then run `mise run render-share-image`, which builds the site's link-preview image
(`site/public/share.png`, 1200×630) from the app icon and two of those screenshots.

## Android

Every push to `main` that changes something the Android app is built from is tested, bundled and signed with the
upload key by the `Android` job in `.github/workflows/ci-cd.yml`, and once `Checks` has passed, the `Google Play` job
uploads that bundle to Google Play's internal track. Pull requests are tested and bundled unsigned. Until the upload
key's secrets exist the bundle stays unsigned and nothing is uploaded; until `PLAY_SERVICE_ACCOUNT_JSON` exists the
signed bundle is kept as the run's `bundle` artifact and not uploaded. Setting both up, the Play Console forms and
the closed test a personal account must run before production are in [play-store.md](play-store.md).

The version code is the time of the build in seconds, so it always rises and a re-run uploads a code Play has not
seen; it fits Android's limit until 2036. The version name is `versionName` in
`android/app/build.gradle.kts`; raise it with `MARKETING_VERSION`, so both apps carry the same version. Release notes
on each upload are CHANGELOG.md's Unreleased section, or the newest version's, cut to Play's 500 characters.

To release a version on Android:

1. Let CI put the build on the internal track, and check it on a phone.
2. Move it to the closed test or production with Testing › Internal testing › Promote release in Play Console, or
   upload the same bundle (the run's `bundle` artifact) with `mise run play upload app-release.aab alpha` or
   `production`. Play reviews closed and production releases.
3. When the listing has changed, `mise run play listing` pushes `android/store/listing.toml` and the graphics. Run
   `mise run render-play-graphics` first if the icon has changed.

A push to `main` that changes `MARKETING_VERSION` to a version with no GitHub release is released by the `Publish
GitHub Release` job in `.github/workflows/ci-cd.yml`, once `Checks` has passed: it publishes the release on that commit
with the version's changelog section as its notes and attaches the signed APK the `Android` job built in the same run,
twice: as `GrogLog-vX.Y.Z.apk`, and as `GrogLog.apk`, so `releases/latest/download/GrogLog.apk` is always the latest.
Releases are immutable once published, so the APKs are attached to a draft that is then published; a retry finishes a
draft left by a failed run, and a published release without both APKs can only be fixed by the next release.
It is signed with the upload key, not the key Play signs installs with, so it installs fresh but does not update over a
Play install, or the other way round. Releases are made only this way; one published by hand gets no APK.

Every run on `main` that builds the Android app also builds and signs the APK, prints its certificate and version, and
keeps it as the run's `apk` artifact for a week, so the latest such run shows whether a release would work.

`mise run play status` shows what each track holds. It authenticates with the service account's key in
`PLAY_SERVICE_ACCOUNT_JSON`.
