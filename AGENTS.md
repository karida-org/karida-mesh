# Notes for agents

Org-wide rules: [Karida agent policy](https://github.com/karida-org/.github/blob/main/docs/agent-policy.md). What the app does and how the code is ordered: [README.md](README.md).

- This repository is for the public: no private links, names, addresses, positions or keys in code, issues and pull requests.
- Work on a branch from `main`, with a pull request into `main`. Merging deploys nothing. If users notice the change, add a line to `CHANGELOG.md`.
- Releases: [docs/releasing.md](docs/releasing.md). Releases, tags and uploads: only Daniel decides.
- New packages need a licence that fits GPL-3.0. Closed libraries do not, for example ML Kit, Play services and Firebase. Check with `./gradlew :app:dependencies --configuration releaseRuntimeClasspath` in `android/`. New libraries of the Android part also go into `third_party/LICENCES.txt`.
- Checks: `dart format` (see [CONTRIBUTING.md](CONTRIBUTING.md)), `flutter analyze lib/app lib/data lib/log lib/notify lib/radio lib/report lib/team lib/theme lib/main.dart test` and `flutter test`. All must be clean.
- Never let a key from the device reach the log or the disk. The only way out is the invitation the user opens. The log holds no message texts, no places, and no email address, code or login key of the account. Tests check this.
- Never commit the settings of a server for accounts (`cloud.json`, `cloud.release.json`), and never a secret key.
- The app says only what the radio really knows. "Received" only after the person's own device confirmed it, never "read".
- The app changes settings only on the SenseCAP T1000-E (and in the demo). Do not add other models to `mayChange` without Daniel's OK.
- The demo is in the released app. Everything made up has to say so, its people, messages, places and keys never go to the disk, and its key is never one from the source code. The log marks where a demo starts, and where it ends if the app was not closed before.
- Tests with real radios: only with the devices Daniel names. Messages really go out to other people.
- Signing with an Apple account and anything in Google Play or the App Store: only Daniel decides.
- `lib/proto/` is generated, `lib/theme/karida_colors.dart` and the icons are copied from `karida-org/brand`. Do not edit them here.
- Texts: change `lib/l10n/*.arb`, always English and Japanese. Japanese must read as written in Japanese, not as a translation.
- Short, plain English, without em-dashes or en-dashes.
