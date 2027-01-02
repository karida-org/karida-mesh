# Changelog

What changes for people who use the app. Newest first. Versions follow [Semantic Versioning](https://semver.org). A version starts with a line like `## 0.2.0 (2027-01-31)`.

## Unreleased

- With the phone or tablet held sideways there is more room for the map: the tabs are on the left, and what you tap opens beside the map, with its main button always in view. The map can still be moved and its buttons still work
- Your plans from Karida Cloud are in the app, if you are signed in: under "Records" on the map, with their points, lines and areas. They are kept on the phone and open without a signal, and the app says whether the map behind a plan is saved too. Send a single point of a plan to your team. If it is changed in the plan later, the app tells you, and sends nothing by itself. You change plans in Karida Cloud. Signing out removes them from the phone
- Four more icons for waypoints: camp, toilet, summit and view. "Car" is now called "Parking", also on waypoints you already have. Karida Cloud has the same twelve
- Save your waypoints and tracks in Karida Cloud, if you are signed in: they are still there with a new phone, and all your phones have the same. After signing in, the app asks, and nothing is sent before you choose "Save in Karida Cloud". You can switch it off or delete what is saved at any time. Messages, positions of others and the keys of your teams are not saved (only in builds that ask for it, none so far)
- Send a waypoint to your team, change it, or delete it for everybody. You choose how long the team sees it, first until the end of the day. Without that, a waypoint stays on your phone as before
- Waypoints from others in the team arrive in the messages, with a notification, and are on the map until they end. Keep a copy for yourself, or hide one. The official Meshtastic apps send the same kind of waypoint

## 0.3.0 (2027-01-02)

- On wide screens, such as an Android tablet or a phone held sideways, text, lists and buttons stay in the middle and the main map fills the screen
- iPad: the app uses the whole screen. The app for iPhone and iPad is not in the App Store yet
- Repaired: when you came back to the app during a recording, it first showed the time and distance from when you left it. On Android 13 and newer, the list of open apps therefore shows no picture of the app during a recording, also while it is paused
- Repaired: in rare cases on a busy phone, the app said it could not confirm a change on your device, although the change was saved

## 0.2.0 (2027-01-01)

- Record your track on Android: start it under "Records" on the map, pause, continue and finish, also in the notification and with the screen off. Every position that counts is saved at once. After a crash, an update or a restart of the phone you can continue or finish it. Your tracks are on the map and in a list, with date, distance and time. They stay on the phone, unless you share one as a GPX file
- The line at the top shows the name of your device. A tap opens its battery, team, model and firmware. If it is not connected, one tap on "Connect" is enough
- Choose how exactly your track is recorded: "Detailed", "Balanced", "Long battery", or "Same as my device" with the settings read from your device. The app only reads them
- While you stand still, a recording rests: it looks for your position less often, and goes on as before when you move. Only on phones that feel when you start to move
- Share all waypoints as a GPX file
- Invitations have an address of Karida, `https://karida.jp/join/`. On Android a tap on the link opens the app and shows the team. Nothing changes before you agree. Without the app, a page explains what to do. Links from `meshtastic.org` still work here by scanning and pasting
- "Invite" has a choice above the QR code: "Karida Mesh", or "Meshtastic" for people who have the official app or Karida Mesh 0.1.1 or older, which cannot read our address
- Sign in to your Karida account with a code by email, now also in the builds for the internal test. The builds for closed and public tests still have no sign-in

## 0.1.1 (2026-12-31)

- Removing a team normally no longer restarts the device. If a restart is needed, the app says so before. Undo still restarts it
- Block a person, with the button next to a message: their messages and notifications are hidden on your phone. "Blocked people" in the "Team" tab undoes it. The person stays in the team
- Report a message or a person to Karida, by an email that you see and send yourself
- Short rules for messages, to agree to once before the first message. They are also under "About this app", with an address to contact
- "Delete account" opens the page of Karida Cloud that explains the steps and what is kept (only in builds with sign-in)
- Repaired: the page with all licences was empty and showed an error
- iPhone (not released yet): a tap or a pull closes the keyboard, the questions of the system are in Japanese or English, a button opens the settings after the camera or Bluetooth was refused, the search for a device says when Bluetooth is off, and the notification for a quick answer arrives also after leaving the app

## 0.1.0 (2026-12-30)

First version, for a small group of testers on Android.

- Find a device, connect by Bluetooth, and connect again by itself
- Messages to the whole team and to one person, with an honest delivery status
- People the device has heard, with time and battery
- Notifications for new messages
- A map, flat or in 3D, with three map types, the last position of each person and, if you want, your own place. The sources of a map type are shown the first time, later behind a small button
- Waypoints: press and hold the map, or set one where you are, with a name, an icon and a note. A list with the nearest first, with direction and distance. They are not sent to anybody
- Search for mountains, huts, stations, towns and other places in Japan by name, see them on the map, and set a waypoint there. Needs the internet
- Save map areas at home and use them without a signal
- The logo is drawn when the app starts, with the name below it. A tap skips it
- Try the app without a device: a demo with made-up people. Nothing is sent by radio, and its messages and teams are not kept
- Join a team by QR code or link, invite others, switch to another team, or remove a team. Undo is possible right after
- Create a team, with a new key, and invite others right away
- The app changes the settings of the SenseCAP T1000-E only, the one model it was tested with
- Start screen, light and dark
- Error reports to Karida, only if you agree. The app asks after the first error, and there is a switch under "About this app"
- Sign in to your Karida account with a code by email, only in builds with the settings for it. The build for testers has no sign-in
- "About this app": version, source code and licences
