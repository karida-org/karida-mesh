# Contributing

Thank you for your interest. The [guide for all Karida projects](https://github.com/karida-org/.github/blob/main/CONTRIBUTING.md) applies here too, with its code of conduct and the sign-off of commits (`git commit --signoff`). This page has what is special about this app.

**Please open an issue before a larger change.** The app is meant to stay small and simple, so not everything that is possible fits.

## Start

You need [Flutter](https://docs.flutter.dev/get-started/install), the version in `.github/workflows/ci.yml`. No radio is needed: run `flutter run` in a simulator, then tap "Find a device" and "Simulated device".

## Rules

- Branch from `main`, and make the pull request into `main`. Released versions have a tag.
- These have to be clean. GitHub runs them for every pull request:

  ```sh
  dart format lib/app lib/data lib/log lib/notify lib/radio lib/report lib/team lib/theme lib/main.dart test
  flutter analyze lib/app lib/data lib/log lib/notify lib/radio lib/report lib/team lib/theme lib/main.dart test
  flutter test
  ```

- Texts are always in English and Japanese (`lib/l10n/*.arb`, then `flutter gen-l10n`). If you write only one of them, say so in the pull request and we add the other.
- If users notice the change, add a line under "Unreleased" in `CHANGELOG.md`.
- Never post keys, invitations or positions of real teams, also not in logs and screenshots.
- A test with a real radio sends real messages to other people. Use your own devices and your own channel.

The rules for the code are in the [README](README.md#rules).

## Licence

Your contribution is under [GPL-3.0](LICENSE) or later, like the rest of our own code.
