# Releasing

`next` holds the work, `main` the released versions. Every released version has a tag and a release on GitHub. A build for testers or a store is always made from such a tag, so that everybody who gets the app also finds its exact source code.

**No build may be given to anybody while a closed library is in the app.** Open today: ML Kit in `mobile_scanner` on Android.

## Version

`version` in `pubspec.yaml`, for example `0.2.0+5`:

- `0.2.0` is what people see. Raise the last number for fixes, the middle one for new features. `1.0.0` is the first version in the stores.
- `5` is the build number. Google Play takes each number only once, so raise it with every release.

## Steps

1. Branch from `next`: raise `version`, and in `CHANGELOG.md` turn "Unreleased" into `## 0.2.0 (2027-01-31)` with an empty "Unreleased" above it. Check with `tool/release_notes.sh v0.2.0`. Pull request into `next`.
2. Pull request from `next` to `main`, merged with a **merge commit**, not squashed. The maintainer decides. Check that `next` still exists afterwards.
3. Tag the merge commit:

   ```sh
   git fetch origin && git tag -s v0.2.0 origin/main -m "Karida Mesh 0.2.0" && git push origin v0.2.0
   ```

   GitHub then makes the release with the notes from the changelog. It stops if tag, version and changelog do not belong together.
4. Check out the tag and build, see below. The maintainer uploads the bundle.

Dependabot makes its weekly updates into `next`, but security updates into `main`, because GitHub always uses the default branch for them. Change the base of such a pull request to `next` before merging.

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

Then for every upload:

1. Check out the tag of the version.
2. Run `tool/build_android_release.sh`. It stops if the bundle is not signed or has the debug key, shows the fingerprint of the key, and uploads nothing.

Google keeps the key the phones check (Play App Signing). The upload key only proves that a bundle comes from us, and Google can replace it if it gets lost.
