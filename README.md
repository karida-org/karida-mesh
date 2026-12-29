# Karida Mesh

A simple phone app for the Meshtastic devices Karida sells (today the SenseCAP T1000-E). Flutter, iPhone and Android, Japanese and English. App id `jp.karida.mesh`.

Private and not published. The message definitions in `third_party/protobufs` (v2.8.4) are GPL-3.0, so the licence has to be decided before the app is given to anybody.

## What works

- Find a device, connect by Bluetooth, stay connected and connect again by itself
- Messages to the whole team (first channel) and to one person, with an honest delivery status
- People the device has heard, with the time and battery
- A notification for new messages while the app is not on the screen, and a number at what is new
- Messages and people stay on the phone without a connection
- A map, flat or in 3D: Karida map, aerial photo or GSI map, with the last position of each person and, if the user wants it, the own place. Works without a device too. Needs the internet, except for what was looked at before
- Join a team with the QR code or link of an invitation, switch between the teams on the device, undo, and invite others. Standard Meshtastic links, only radio settings for Japan. **Only with the simulated device so far**

It does not change the settings of a real device yet (`mayChange` in `app_controller.dart`). Not there yet: saving map areas, messages of other channels, opening links from other apps, creating a team, ping, sending the own place, waypoints, recording, everything with Karida Cloud.

## Code

- `lib/radio/`: Bluetooth, reading and sending, simulated device (only in test builds)
- `lib/team/`: invitations, and what joining would change
- `lib/data/`: messages, delivery status, database on the phone
- `lib/notify/`: notifications of the phone, nothing over the internet
- `lib/app/`: screens, and connecting again after the system closed the app
- `lib/app/map/`: the map tab. Only `phone_map.dart`, `people_layer.dart` and `own_place.dart` know the map package, tests use `test/simple_map.dart` instead
- `lib/l10n/`: texts. Change the `.arb` files, always both languages, then run `flutter gen-l10n`
- `lib/theme/karida_colors.dart`: copied from the `brand` repository, do not edit here
- `ios/Runner/AppDelegate.swift`, `android/.../MeshApp.kt`: keep the app code running without a screen

## Map

- Package `maplibre` 0.5, chosen because it has 3D on phones. It and its engine are new (December 2026), so check the map on both phones after every update.
- Styles come from `https://maps.karida.jp/styles/`. Their addresses never change. Another server for tests: `--dart-define=MAPS=http://...`
- Every style needs a height source with the name `relief`, and the aerial photo a layer with the name `photo`. What lies above it can be switched off.
- People are always shown, also behind a mountain in 3D.
- The own place is read only while the map is on the screen (`PlaceStream` in the Kotlin and Swift code). It uses what the phone itself offers, without a closed library of Google. It is not sent to anybody.
- It does not run in the simulator on Intel Macs.

## Rules

- Settings are changed only by `SettingsWriter`. Before a restart the device reports values it has not saved, so equal values alone are no proof. Transmit power is never changed.
- Keys from the device never reach the log or the disk. They are only in memory (`DeviceSettings`) and leave the app only as an invitation, when the user opens it. The log holds no message texts and no places.
- "Received" only when the person's own device confirmed it. Never "read".
- Without a person's key the app does not send them a private message, because the firmware would then use the channel key.

Check: `flutter analyze lib/app lib/data lib/log lib/notify lib/radio lib/team lib/theme lib/main.dart test` and `flutter test`

Start without a device: `flutter run` in a simulator, then "Find a device" and "Simulated device".

## Start screen and icons

Copied from `icons/app/` in the `brand` repository. The start screen is `splash-1152.png` and `splash-dark-1152.png` on the colour `ground`: `android/app/src/main/res/` (`drawable*/`, `values*/`) and `ios/Runner/Assets.xcassets/` (`LaunchImage`, `Ground`).

## Build for Google Play

`flutter build appbundle --release` works for everybody. Without the upload key the bundle is signed with the debug key, and Google Play does not accept it.

With the upload key, set up once per computer:

1. Keep the key outside of this repository and name it in `android/key.properties` (never committed, no password in it):

   ```properties
   storeFile=/absolute/path/to/karida-mesh-upload.jks
   keyAlias=upload
   ```

2. Set `KARIDA_MESH_UPLOAD_PASSWORD_REF` to the address of the password in 1Password, `op://<vault>/<item>/<field>`. The key and its password are the same item there.

Then for every upload:

1. Raise the number after the `+` in `version` of `pubspec.yaml`. Google Play takes each number only once.
2. Commit, and run `tool/build_android_release.sh`. It stops if the bundle is not signed or has the debug key, shows the fingerprint of the key, and uploads nothing.

Google keeps the key the phones check (Play App Signing). The upload key only proves that a bundle comes from us, and Google can replace it if it gets lost.
