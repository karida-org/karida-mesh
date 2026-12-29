# Karida Mesh

A simple phone app for the Meshtastic devices Karida sells (today the SenseCAP T1000-E). Flutter, iPhone and Android, Japanese and English. App id `jp.karida.mesh`.

Private and not published. The message definitions in `third_party/protobufs` (v2.8.4) are GPL-3.0, so the licence has to be decided before the app is given to anybody.

## What works

- Find a device, connect by Bluetooth, stay connected and connect again by itself
- Messages to the whole team (first channel) and to one person, with an honest delivery status
- People the device has heard, with the time and battery
- A notification for new messages while the app is not on the screen, and a number at what is new
- Messages and people stay on the phone without a connection

It never writes a setting to a device. Not there yet: map, other channels, link and QR code, ping, last location, waypoints, recording, everything with Karida Cloud.

## Code

- `lib/radio/`: Bluetooth, reading and sending, simulated device (only in test builds)
- `lib/data/`: messages, delivery status, database on the phone
- `lib/notify/`: notifications of the phone, nothing over the internet
- `lib/app/`: screens, and connecting again after the system closed the app
- `lib/l10n/`: texts. Change the `.arb` files, always both languages, then run `flutter gen-l10n`
- `lib/theme/karida_colors.dart`: copied from the `brand` repository, do not edit here
- `ios/Runner/AppDelegate.swift`, `android/.../MeshApp.kt`: keep the app code running without a screen

## Rules

- Keys from the device never reach the screen, the log or the disk. The log holds no message texts and no places.
- "Received" only when the person's own device confirmed it. Never "read".
- Without a person's key the app does not send them a private message, because the firmware would then use the channel key.

Check: `flutter analyze lib/app lib/data lib/log lib/notify lib/radio lib/theme lib/main.dart test` and `flutter test`

Start without a device: `flutter run` in a simulator, then "Find a device" and "Simulated device".
