# Karida Mesh

A simple phone app for the Meshtastic devices Karida sells (today the SenseCAP T1000-E). Flutter, iPhone, iPad and Android, Japanese and English. App id `jp.karida.mesh`.

In development, not in the app stores yet. For now it is for a small group of testers on Android. What changed: [CHANGELOG.md](CHANGELOG.md).

Want to help? See [CONTRIBUTING.md](CONTRIBUTING.md). Security problems: see [SECURITY.md](SECURITY.md).

## What works

- Find a device, connect by Bluetooth, stay connected and connect again by itself
- Messages to the whole team (first channel) and to one person, with an honest delivery status
- People the device has heard, with the time and battery
- A notification for new messages while the app is not on the screen, and a number at what is new
- Messages and people stay on the phone without a connection
- Block a person: messages and notifications hidden, only on this phone. The radio does not know about it, so the person still gets what is sent to the team
- Report a message or a person by an email to Karida that the user sends, and rules for messages to agree to before the first one
- A map, flat or in 3D: Karida map, aerial photo or GSI map, with the last position of each person and, if the user wants it, the own place. Works without a device too
- Search for places in Japan by name, in Japanese, kana and Latin letters. Not for addresses, and only with internet. A found place can become a waypoint
- Saved map areas of 5 to 20 km for places without a signal, only the Karida map
- Waypoints of the user, with name, icon and note, on the map and in a list. Only sent to the team if the user chooses it. All of them can be shared as a GPX file. On an iPhone they are part of the user's own backup, like the messages
- Send a waypoint to the team, with an end, change it, or delete it for everybody. Only the device that sent it can change it. Not on the public channel
- Waypoints from others in the team, in the messages and on the map until they end. The standard Meshtastic message. Keep a copy, or hide one
- Tracks of the own way, only on Android so far: record, pause, finish, name, see on the map, share as a GPX file. Kept on the phone and not sent to anybody, unless the person [saves in Karida Cloud](#saving-in-karida-cloud). Works without a device, an account or a signal
- Save own waypoints and tracks in Karida Cloud, and have the same on several phones, if the person is signed in and agreed (only in builds with `CLOUD_BACKUP`)
- Plans drawn in Karida Cloud, only to look at, also without a signal, and single points of them for the team, see [Plans](#plans). Only if the person is signed in
- Sign in to a Karida account with a code by email, if the build has the settings for it. Needed only for plans and for saving in Karida Cloud
- A demo for people without a device: "Try without a device" on the "Devices" tab, also in the released app. Made-up people, marked as a demo everywhere, and nothing is sent by radio. Reviewers of the app stores use it too
- Join a team with the QR code or link of an invitation, switch between the teams on the device, remove one, undo, and invite others. Standard Meshtastic links, only radio settings for Japan.
- Create a team: a name, a new random key, and then the invitation. The team in use before stays on the device.

It changes the settings of a SenseCAP T1000-E only (`mayChange` in `app_controller.dart`). That is the only model this was tested with, on firmware 2.7.15. Not there yet: messages of other channels, ping, sending the own place, recording tracks on an iPhone, drawing or changing a plan.

## Code

- `lib/radio/`: Bluetooth, reading and sending, simulated device (for the demo and the tests)
- `lib/team/`: invitations, new teams, and what joining would change. A new team is an invitation with a new key, so it takes the same way as joining
- `lib/data/`: messages, delivery status, waypoints, database on the phone
- `lib/notify/`: notifications of the phone, nothing over the internet
- `lib/app/`: screens, and connecting again after the system closed the app
- `lib/app/safety/`: blocking and reporting people, and the rules for messages. The app itself sends nothing. If the rules change, raise `RulesStore.version`
- `lib/app/backup/`: saving in Karida Cloud: when it runs, the question after the sign-in and the part of the account page, see below
- `lib/app/plans/`, `lib/app/map/plans/`: the pages with the plans, and a plan on the map, see below
- `lib/app/account/`: signing in to the Karida account, see below
- `lib/app/map/`: the map tab. Only `phone_map.dart`, `people_layer.dart`, `frame_layer.dart`, `own_place.dart` and `phone_areas.dart` know the map package, tests use `test/simple_map.dart` and `test/simple_areas.dart` instead
- `lib/app/map/waypoints/`: setting, changing and listing waypoints. `waypoint_flow.dart` puts the pages in order
- `lib/app/map/tracks/`: recording and showing tracks. `track_recorder.dart` is the recording itself, `track_line.dart` decides which positions count, `track_phone.dart` talks to the phone
- `lib/app/map/gpx/`: GPX files of tracks and waypoints
- `lib/app/map/search/`: searching for a place by its name. Tests give `KaridaMesh` their own `search`
- `lib/l10n/`: texts. Change the `.arb` files, always both languages, then run `flutter gen-l10n`
- `lib/theme/karida_colors.dart`: copied from the `brand` repository, do not edit here
- `ios/Runner/AppDelegate.swift`, `android/.../MeshApp.kt`: keep the app code running without a screen
- `ios/Runner/SceneDelegate.swift`: a little more time after leaving the app, see "iPhone"
- `lib/app/licences.dart`: licences that Flutter does not list by itself

## Map

- Package `maplibre` 0.5, chosen because it has 3D on phones. It and its engine are new (December 2026), so check the map on both phones after every update.
- Styles come from `https://maps.karida.jp/styles/`. Their addresses never change. Another server for tests: `--dart-define=MAPS=http://...`
- Every style needs a height source with the name `relief`, and the aerial photo a layer with the name `photo`. What lies above it can be switched off.
- People and waypoints are always shown, also behind a mountain in 3D.
- The own place is read only while the map is on the screen (`PlaceStream` in the Kotlin and Swift code) or a track is recorded, see below. It uses what the phone itself offers, without a closed library of Google. It is not sent to anybody. Finished tracks are, if the person [saves in Karida Cloud](#saving-in-karida-cloud). All maps share one stream, because the channel serves one listener only.
- The search asks `https://maps.karida.jp/search`. It sends the words, and the middle of the map rounded to about 10 km, so that close places come first. Never the own place, and nothing about the user or the device. The server keeps no record of searches from the app.
- The place of a waypoint is chosen on a flat map, so that the pin shows exactly one place.
- Saved areas are kept by the map package, together with everything it has loaded (`PhoneAreas`). Each area is saved in Japanese and English, which share nearly all data. An area is "ready" only when both are complete.
- It does not run in the simulator on Intel Macs.

## Tracks

- The positions of a recording come only from `TrackSource.kt`. `KeepAliveService.kt` keeps the app running with one permanent notification, for the device and the recording together. The permission "while using the app" is enough, because a recording always starts on the screen. The app never asks for "all the time".
- Every position that counts goes to the database at once, together with the distance and the time. A track without an end is a recording that is running, paused or was interrupted.
- When Android closed the app, a recording cannot go on by itself. The app says so in a notification (`TrackReminder.kt`, also after an update or a restart) and asks whether to continue or finish.
- How exactly is a choice (`track_pace.dart`): how often to look, the least distance, and the longest time without a point. These are the same three settings, with the same rule, as "smart position" of Meshtastic. "Same as my device" reads them from the connected device and never writes them. 0 there means the default of the firmware, and the interval of its GPS counts too, because the device cannot send a new position before it has looked for one. Not possible with smart position off, with more than 5 minutes between two positions, or with more than 500 m.
- After 2 minutes in one place the recording lets GPS rest (`track_rest.dart`). The motion sensor of Android (`TYPE_SIGNIFICANT_MOTION`, no permission, not on every phone) wakes it, and a look every 3 minutes in case it felt nothing. A rest is not a gap. After 10 minutes without a good position the app says that it is looking for it, without a warning, because that is normal in a building. The map on the screen still uses GPS for the own place, so the texts say that the recording rests.
- A pause and the end keep the last good position too, if it is farther away than its accuracy and 10 m. Otherwise up to one least distance would be missing.
- The explanation before the first recording starts with the sentence that Google Play asks for ("location", "closed or not in use"). It comes before Android's own question, each time Android will ask, and once also if the location is allowed already.
- No position for 2 minutes (longer if the app looks less than every 30 seconds), a pause or a jump makes a gap: a dotted line on the map, not counted in the distance, and an own segment in the GPX file.
- The tables of the tracks are made when they are missing, without a new version number of the database.
- The log says only that a recording started, paused or ended, never where.
- Tests use `test/track_phone_mock.dart` instead of the phone.

## Account

The server comes from the build. Without these three settings the app has no "Account" entry, and everything else works the same. The key is the publishable one of Supabase, **never a secret key**: the app does not start with one.

```sh
flutter run --dart-define-from-file=cloud.json   # git ignores this file
```

```json
{ "CLOUD_URL": "https://....supabase.co", "CLOUD_KEY": "sb_publishable_...", "CLOUD_SITE": "https://..." }
```

- "Signed in" means that there is a login on the phone, also when it has expired. Never ask `isExpired` to decide what somebody may see.
- Only the server can end a login, and only with the answers listed in `cloud_client.dart`. Everything else counts as "no internet".
- Only `AccountController` renews the login. Its key works once, so a second client would sign the person out.
- The login is in the Keychain or behind the Android Keystore, and never moves to another phone, also not with a backup.
- Without a screen, when the system starts the app for the radio, nothing asks the internet.
- It uses the package `gotrue`, the sign-in part of `supabase_flutter`. The rest is for links, passkeys and live updates, which the app does not need.
- "Delete account" opens the page of Karida Cloud that explains how to delete it and leads to the button. Google Play and the App Store ask for a way to start this in the app.
- Tests use `test/fake_cloud.dart` instead of a server.

## Saving in Karida Cloud

Only with `"CLOUD_BACKUP": "true"` next to the three settings of the account. Before a build with it goes to anybody, also to testers, the server needs its functions, the website its pages for what is saved (the app points to them), and the privacy policy, the store texts, the data safety form and the declaration about the location have to say it.

- Nothing is sent before the person has answered the question after the sign-in. It has two buttons, and no switch that is on already, because exact places need a clear yes. If somebody else was signed in on this phone before, "Not now" is the large one. The answer is in the table `backup_choice`.
- `BackupController` decides when it runs: when the app comes to the front, 3 seconds after a change, and when the app is left with a change that is not saved yet. After an error it waits longer each time, from 5 seconds to 30 minutes, or to one minute if there was no answer, for example without internet.
- `lib/data/sync/` does the exchange and knows nothing of screens or of the sign-in.
- If the saved data was deleted, from any phone, all phones switch saving off and keep what they have. None fills a new backup by itself. One exception: a phone on which the person said yes, but that had no internet since, does not know of a backup that was made and deleted on another phone in the meantime. It saves as the person asked there.
- Renewing the login can take a while. So `CloudSyncServer` looks right before each request whether the same person is signed in and saving is still on.
- What a person deletes while saving is off goes to Karida Cloud when that person saves from this phone again. It is forgotten if somebody else saves from this phone in between, so the app points to the website.
- The page never says "all saved" while something is waiting.
- Tests use `test/fake_sync_cloud.dart` instead of a server.

## Plans

The app loads the plans of the person who is signed in and never changes them. In Karida Cloud they are the table `trip_plans`.

- `PlansController` asks for the numbers of all plans and their revisions when the app comes to the front and when somebody opens the list. It loads only what has changed, and keeps all plans, without a choice.
- A plan can hold what this version does not know, because Karida Cloud is newer. `Plan` leaves that out and shows the rest.
- The plans go when the person signs out or somebody else signs in. They stay when the server ended the login or the phone cannot read it, because somebody outdoors still needs them.
- A point for the team is sent like a waypoint of the phone, but with a number below 0 (`PlanStore.number`, `TeamWaypoint.isOfPlan`). The number stays the same, so a point that is sent again replaces the one the team has. After signing out the team still sees it, and the app can still delete it there.
- The app never sends by itself when a plan was changed. It shows the old and the new place.
- No name, note or place of a plan goes into the log.
- Before a build with this goes to anybody, the privacy policy has to say that the app loads the plans and keeps them on the phone.
- Tests use `test/plan_cloud.dart` instead of a server.

## Invitations

An invitation is the standard data of Meshtastic behind our address: `https://karida.jp/join/#<data>`, or `https://karida.jp/join/?add=true#<data>`. The app reads this and the same with `https://meshtastic.org/e/`, by scanning and pasting. The official Meshtastic app accepts only its own address, so "Invite" has a choice between the two apps, starting with Karida Mesh.

- The part behind the `#` holds the key of the team. Browsers do not send it to a server. Never put it into the query, a log or a report. The page at our address keeps it in the browser, where the address also stays in the history.
- A tapped link only opens the page that shows the team and asks. It is untrusted: `TeamLink.parse` checks it like a scanned one.
- Android: `LinkActivity` takes the link, so that the key never gets into the list of recent apps. It works while `https://karida.jp/.well-known/assetlinks.json` names the fingerprint of the key Google Play signs with. Builds signed with another key open the page in the browser. To test one: `adb shell pm set-app-links --package jp.karida.mesh 1 karida.jp`, then `adb shell pm set-app-links-user-selection --user 0 --package jp.karida.mesh true karida.jp`.
- iPhone: the code is there, but a tap still opens the page in the browser. Missing: the Apple team id in `https://karida.jp/.well-known/apple-app-site-association`, "Associated Domains" switched on for `jp.karida.mesh` in the Apple account, and `CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements` in the three configurations of the target "Runner". The last one comes after the switch in the Apple account, because otherwise Xcode cannot sign the app.
- The address is in `TeamLink.karida`, `AndroidManifest.xml`, `LinkActivity.kt`, `AppDelegate.swift` and `Runner.entitlements`. It never changes: links that were sent stay in use.

## iPhone

- An iPhone has no permanent service like Android. The system stops the app soon after the person leaves it, and wakes it when the connected radio sends something (`UIBackgroundModes` and the restore identifier of `universal_ble`). If the person closes the app in the app switcher, nothing arrives until they open it again.
- `AWhileLonger` in `SceneDelegate.swift` asks for up to 20 seconds, enough for the answer to a message just sent.
- An iPhone asks for Bluetooth, the camera and the place only once. After a "no" the app offers the settings.
- The questions are in `ios/Runner/en.lproj` and `ja.lproj`, the English ones also in `Info.plist`. Keep all in step.
- `ios/Runner/PrivacyInfo.xcprivacy` says which data the app collects. It must agree with the answers in App Store Connect and with the privacy policy.
- The app runs on the iPhone and on the iPad, there on the full screen and in every orientation. Once a version with iPad support is in the App Store, Apple does not allow taking it back, and the store then wants iPad pictures.
- `ITSAppUsesNonExemptEncryption` in `Info.plist` is NO. This holds only while the app is not offered in France, see the comment there.
- A simulator has no Bluetooth. Build for it without signing: `flutter build ios --simulator --debug`

## Rules

- Settings are changed only by `SettingsWriter`. Before a restart the device reports values it has not saved, so equal values alone are no proof. Only removing a team works without a restart: each channel is then saved at once. Transmit power is never changed.
- Keys from the device never reach the log or the disk. They are only in memory (`DeviceSettings`) and leave the app only as an invitation, when the user opens it. The log holds no message texts, no places, no waypoints, no search words, and nothing of the account: no address, code or login key.
- "Received" only when the person's own device confirmed it. Never "read".
- Error reports (`lib/report/`) only from Karida's own builds, and only after the user agreed. The report is written field by field and never holds the text of an error, because that can hold a name or a place. There is no Sentry package in the app: those collect more by themselves. Crashes of the Android or iPhone part itself are not in these reports.
- Without a person's key the app does not send them a private message, because the firmware would then use the channel key.

Check: `dart format` (see [CONTRIBUTING.md](CONTRIBUTING.md)), `flutter analyze lib/app lib/data lib/log lib/notify lib/radio lib/report lib/team lib/theme lib/main.dart test` and `flutter test`

Start without a device: `flutter run` in a simulator, then "Try without a device". The demo starts new each time: its messages and people are only in memory (`isDemo` in `app_controller.dart`), and its team gets a new key.

## Start screen and icons

Copied from `icons/app/` in the `brand` repository. The still start screen shows only the three seeds of the logo on the colour `ground`, because the app then draws the rest (`lib/app/start/`). So its pictures are made for this app and are not the `splash-*.png` files from `brand`: `android/app/src/main/res/` (`drawable*/`, `values*/`) and `ios/Runner/Assets.xcassets/` (`LaunchImage`, `Ground`).

## Releases

Versions, tags and the build for Google Play: [docs/releasing.md](docs/releasing.md).

## Licence

The app as a whole is under [GPL-3.0](LICENSE). Our own code may also be used under any later version. Copyright 2026 Karida.

- `third_party/protobufs` (v2.8.4) and the code made from it in `lib/proto/` come from the [Meshtastic project](https://github.com/meshtastic/protobufs), GPL-3.0.
- The app has no closed libraries. The QR scanner uses ZXing on Android and the reader of the system on iPhone.
- The app shows all licences under "About this app". Those of the Android libraries, which Flutter does not know, are in `third_party/LICENCES.txt`.
- The name on the start screen is set in M PLUS Rounded 1c, [SIL Open Font License 1.1](assets/fonts/OFL.txt).
- The licence gives no right to use the name Karida or the logo as a trademark. If you publish your own version, please give it another name and logo.

Meshtastic® is a registered trademark of Meshtastic LLC. Karida Mesh is an independent app and is not affiliated with or endorsed by Meshtastic LLC.
