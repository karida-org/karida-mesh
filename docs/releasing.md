# Releasing

The work goes into `main`. Every released version has a tag and a release on GitHub. A build for testers or a store is made from such a tag, so that everybody who gets the app also finds its exact source code. The one exception is uploading the same version again, see the end of this page.

**No build may be given to anybody while a closed library is in the app.** How to check: [AGENTS.md](../AGENTS.md).

## Version

`version` in `pubspec.yaml`, for example `0.2.0+5`:

- `0.2.0` is what people see. Raise the last number for fixes, the middle one for new features. `1.0.0` is the first version in the stores.
- `5` is the build number. Google Play takes each number only once, so raise it with every release.

## Steps

1. Branch from `main`: raise `version`, and in `CHANGELOG.md` turn "Unreleased" into `## 0.2.0 (2027-01-31)` with an empty "Unreleased" above it. Check with `tool/release_notes.sh v0.2.0`. Pull request into `main`; the maintainer decides when to release.
2. Tag the commit this pull request made on `main`, not simply the newest one:

   ```sh
   git fetch origin && git tag -s v0.2.0 <commit> -m "Karida Mesh 0.2.0" && git push origin v0.2.0
   ```

   GitHub then makes the release with the notes from the changelog. It stops if tag, version and changelog do not belong together.
3. Check out the tag and build, see below. The maintainer uploads the bundle.

A released tag is never moved. If something is wrong, make a new version.

## Build for Google Play

`flutter build appbundle --release` works for everybody. Without the upload key the bundle is signed with the debug key, and Google Play does not accept it.

With the upload key, set up once per computer:

1. Keep the key outside of this repository and name it in `android/key.properties` (never committed, no password in it):

   ```properties
   storeFile=/absolute/path/to/karida-mesh-upload.jks
   keyAlias=upload
   ```

2. Set `KARIDA_MESH_UPLOAD_PASSWORD_REF` to the address of the password in 1Password, `op://<vault>/<item>/<field>`. The key and its password are the same item there.

3. Set `KARIDA_MESH_REPORTS` to the address (DSN) of the Sentry project, `https://<key>@<host>/<project>`. It is not a secret, because it is in every build and allows only sending. It stays out of this repository, so that builds made by others send nothing to Karida. In the Sentry project, under "Security & Privacy", "Prevent Storing of IP Addresses" has to be on, and there has to be the rule "[Remove] [Anything] from [$user.geo.**]". Without the rule Sentry saves the city it guesses from the connection. Check with a test report that "Geography" is not there.

Then for every upload:

1. Check out the tag of the version. For a build with accounts, put `cloud.release.json` there with the production server for accounts (the format is under "Account" in the [README](../README.md)). The script checks it and shows the address: make sure that it is not a test server. Without the file the app has no "Account" entry, and the script says so. **For a closed or public track, delete the file if it is there**, because git ignores it and the script includes it. These builds have no accounts for now: reviewers cannot get the code by email, and the review form says that they can use everything. For the radio they use the demo, so check "Try without a device" in every release.
2. Run `tool/build_android_release.sh`. It stops if the bundle is not signed or has the debug key, shows the fingerprint of the key, and uploads nothing.

In Play Console, check the label next to the uploaded bundle before you start the release: it has to say "Automatic protection is off". With the installer check on, Google adds its own closed code to the app. It was switched off for the whole app on 2026-12-30.

If a bundle has to be uploaded again without any change to the app, raise only the build number, in a pull request into `main`, and build from the commit it made there. This is the one exception to building from a tag: the tag of the version stays where it is. Before the build, compare that commit with the tag, for example `git diff --stat v0.1.0 <commit>`: apart from the build number, only texts that are not in the app may differ. If `main` has moved on, make a new version instead. That is how 0.1.0 became build 2: apart from this number, its code is the same as at the tag `v0.1.0`. (That bundle was built from the pull request, before it was merged.)

Google keeps the key the phones check (Play App Signing). The upload key only proves that a bundle comes from us, and Google can replace it if it gets lost.
