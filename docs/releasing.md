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
3. Check out the tag, build and upload, see below. The maintainer decides about every upload.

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

### Upload to the internal test

The bundle can be uploaded by hand in Play Console, or with `tool/play_upload.sh`. The script knows only the internal test, not the closed test or the store.

Set up once per computer:

1. Install `gcloud` and `jq`, and log in with a configuration of its own: `gcloud auth login --configuration=<name>`. The same command helps when the login has expired.
2. Set `CLOUDSDK_ACTIVE_CONFIG_NAME` to that name, and `KARIDA_MESH_PLAY_SERVICE_ACCOUNT` to the address of the service account. There is no key file. In the Google Cloud project of the service account, "Google Play Android Developer API" and "IAM Service Account Credentials API" have to be on, and your account needs the role "Service Account Token Creator" on the service account.
3. In Play Console, under "Users and permissions", the service account needs these rights for this app, and no right for production: "View app information (read-only)", "Edit and delete draft apps" and "Release apps to testing tracks".

Then for every upload:

1. Write what is new for testers into two text files, English and Japanese, at most 500 characters each. Keep them outside of this repository.
2. `tool/play_upload.sh --draft --notes-en en.txt --notes-ja ja.txt` uploads the bundle as a draft. Testers keep the version they have. A draft that is already there is replaced.
3. Check the label in Play Console, see below.
4. `tool/play_upload.sh --publish-draft 5`, with the build number, gives the draft to the testers.

`tool/play_upload.sh --status` shows what is in the internal test and changes nothing.

If `--publish-draft` is refused because of a foreground service, the version uses a type of foreground service (`foregroundServiceType` in `AndroidManifest.xml`) that Google Play does not know of this app yet. This was so with 0.2.0, the first version that records tracks. The script cannot answer this: start the release once in Play Console, which asks what the service is for and wants the link to a short video of it. Prepare both before the upload of such a version. The answers are for the maintainer to confirm.

### Automatic protection

In Play Console, check the label next to the uploaded bundle before you start the release: it has to say "Automatic protection is off". With the installer check on, Google adds its own closed code to the app. It was switched off for the whole app on 2026-12-30.

### The same version again

If a bundle has to be uploaded again without any change to the app, raise only the build number, in a pull request into `main`, and build from the commit it made there. This is the one exception to building from a tag: the tag of the version stays where it is. Before the build, compare that commit with the tag, for example `git diff v0.1.0 <commit>`: apart from the build number, only texts that are not in the app may differ. If `main` has moved on, make a new version instead. That is how 0.1.0 became build 2: apart from this number, its code is the same as at the tag `v0.1.0`. (That bundle was built from the pull request, before it was merged.)

Google keeps the key the phones check (Play App Signing). The upload key only proves that a bundle comes from us, and Google can replace it if it gets lost.
