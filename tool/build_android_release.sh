#!/usr/bin/env bash
# Builds the app bundle for Google Play, signed with the upload key. Uploads nothing.
#
#   tool/build_android_release.sh
#
# android/key.properties (never committed) says where the key is. The password stays in
# 1Password: KARIDA_MESH_UPLOAD_PASSWORD_REF holds only its address, op://<vault>/<item>/<field>.
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "$1" >&2; exit 1; }

case "${KARIDA_MESH_UPLOAD_PASSWORD_REF:-}" in
  op://?*/?*/?*) ;;
  *) fail "Set KARIDA_MESH_UPLOAD_PASSWORD_REF to the address of the password in 1Password (op://...), not to the password." ;;
esac
[ -f android/key.properties ] || fail "android/key.properties is missing, see docs/releasing.md."
if grep -q 'Password' android/key.properties; then
  fail "Take the password out of android/key.properties. It comes from 1Password."
fi
for tool in op flutter dart; do
  command -v "$tool" >/dev/null || fail "$tool is missing."
done
# macOS has a keytool that does nothing without Java, so it has to run.
keytool -help >/dev/null 2>&1 || fail "keytool is missing. It comes with Java."
changes="$(git status --porcelain)" || fail "Cannot ask git for changes."
[ -z "$changes" ] || fail "There are changes that are not committed. Google Play should only get what is in git."

# The server for accounts, see docs/releasing.md. Git ignores the file, and the key in it is public.
# Not cloud.json: that one is often for a test server.
cloud=cloud.release.json
if [ -f "$cloud" ]; then
  dart tool/check_cloud.dart "$cloud" || fail "Correct $cloud, or take it away for a build without accounts."
else
  echo "No $cloud: this build has no accounts." >&2
fi

version="$(awk '/^version:/ {print $2; exit}' pubspec.yaml)"
built=build/app/outputs/bundle/release/app-release.aab
bundle="build/karida-mesh-$version.aab"
rm -f "$built" "$bundle" # never take an old bundle for the new one

export KARIDA_MESH_UPLOAD_PASSWORD="$KARIDA_MESH_UPLOAD_PASSWORD_REF"
unset KARIDA_MESH_UPLOAD_PASSWORD_REF
# A Gradle daemon would keep the password in memory for hours.
export GRADLE_OPTS="${GRADLE_OPTS:-} -Dorg.gradle.daemon=false"
settings=()
if [ -n "${KARIDA_MESH_REPORTS:-}" ]; then
  settings+=("--dart-define=KARIDA_MESH_REPORTS=$KARIDA_MESH_REPORTS")
else
  echo "KARIDA_MESH_REPORTS is not set: this build cannot send error reports." >&2
fi
if [ -f "$cloud" ]; then
  settings+=("--dart-define-from-file=$cloud")
fi
# macOS has an old bash that takes an empty list for a mistake.
op run -- flutter build appbundle --release ${settings[@]+"${settings[@]}"}

signer="$(keytool -printcert -jarfile "$built")" || fail "Cannot read who signed the bundle."
case "$signer" in
  *SHA256:*) ;;
  *) fail "The bundle is not signed." ;;
esac
case "$signer" in
  *"CN=Android Debug"*) fail "The bundle is signed with the debug key. Google Play does not accept it." ;;
esac
cp "$built" "$bundle"
echo "Bundle: $bundle"
echo "Signed with: $(awk '/SHA256:/ {print $2; exit}' <<<"$signer")"
