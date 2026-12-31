#!/usr/bin/env bash
# Brings the bundle to the internal testers in Google Play, in two steps.
#
#   tool/play_upload.sh --status                               shows what is there, changes nothing
#   tool/play_upload.sh --draft --notes-en FILE --notes-ja FILE [bundle.aab]
#   tool/play_upload.sh --publish-draft BUILD                  gives the draft to the testers
#
# The bundle is the one of tool/build_android_release.sh, if none is named. A draft reaches
# nobody, and testers keep the version they have. It replaces a draft that is already there, also
# one made by hand. BUILD is the build number of the draft.
#
# There is no key file: your own gcloud login gets a short-lived token of a service account.
#   KARIDA_MESH_PLAY_SERVICE_ACCOUNT  the address of the service account
#   CLOUDSDK_ACTIVE_CONFIG_NAME       the gcloud configuration with your login
set -euo pipefail

package=jp.karida.mesh
track=internal
google=https://androidpublisher.googleapis.com
app="androidpublisher/v3/applications/$package"

fail() { echo "$1" >&2; exit 1; }
usage() { awk 'NR > 1 { if (!/^#/) exit; sub(/^# ?/, ""); print }' "$0" >&2; exit "${1:-2}"; }

mode="" build="" notes_en="" notes_ja="" bundle=""
set_mode() { [ -z "$mode" ] || usage; mode="$1"; }
while [ $# -gt 0 ]; do
  case "$1" in
    --status) set_mode status ;;
    --draft) set_mode draft ;;
    --publish-draft) set_mode publish; [ $# -ge 2 ] || usage; build="$2"; shift ;;
    --notes-en) [ $# -ge 2 ] || usage; notes_en="$2"; shift ;;
    --notes-ja) [ $# -ge 2 ] || usage; notes_ja="$2"; shift ;;
    -h|--help) usage 0 ;;
    -*) echo "Unknown option: $1" >&2; usage ;;
    *) [ -z "$bundle" ] || usage; bundle="$1" ;;
  esac
  shift
done
[ -n "$mode" ] || usage
if [ "$mode" != draft ] && [ -n "$notes_en$notes_ja$bundle" ]; then
  fail "Notes and a bundle belong to --draft."
fi

for name in KARIDA_MESH_PLAY_SERVICE_ACCOUNT CLOUDSDK_ACTIVE_CONFIG_NAME; do
  # Both are required, so that never just any login on this computer is used.
  [ -n "${!name:-}" ] || fail "Set $name, see docs/releasing.md."
done
export CLOUDSDK_ACTIVE_CONFIG_NAME
for tool in gcloud curl jq; do
  command -v "$tool" >/dev/null || fail "$tool is missing."
done

read_notes() { # file; prints the text without empty lines at the end
  local text
  [ -n "$1" ] || fail "Release notes are needed in both languages: --notes-en FILE --notes-ja FILE."
  [ -f "$1" ] || fail "There is no file $1."
  iconv -f UTF-8 -t UTF-8 "$1" >/dev/null 2>&1 || fail "$1 is not saved as UTF-8."
  text="$(cat "$1")"
  [ -n "$text" ] || fail "$1 is empty."
  # jq counts characters, not bytes. Google takes at most 500.
  [ "$(jq -rn --arg t "$text" '$t | length')" -le 500 ] || fail "$1 is longer than 500 characters."
  printf '%s' "$text"
}

if [ "$mode" = publish ]; then
  case "$build" in ''|*[!0-9]*) fail "--publish-draft needs the build number, for example 5." ;; esac
fi
if [ "$mode" = draft ]; then
  keytool -help >/dev/null 2>&1 || fail "keytool is missing. It comes with Java."
  text_en="$(read_notes "$notes_en")"
  text_ja="$(read_notes "$notes_ja")"
  root="$(cd "$(dirname "$0")/.." && pwd)"
  version="$(awk '/^version:/ {print $2; exit}' "$root/pubspec.yaml")"
  build="${version##*+}"
  bundle="${bundle:-$root/build/karida-mesh-$version.aab}"
  # The name carries the version, so that an old bundle is not taken for the new one.
  [ "$(basename "$bundle")" = "karida-mesh-$version.aab" ] ||
    fail "$bundle does not belong to version $version in pubspec.yaml."
  [ -f "$bundle" ] || fail "There is no $bundle. Run tool/build_android_release.sh first."
  signer="$(keytool -printcert -jarfile "$bundle")" || fail "Cannot read who signed the bundle."
  case "$signer" in *SHA256:*) ;; *) fail "The bundle is not signed." ;; esac
  case "$signer" in *"CN=Android Debug"*) fail "The bundle is signed with the debug key." ;; esac
fi

call() { # method address [more for curl]; prints the answer, or fails with Google's message
  local method="$1" address="$2" answer status complete=yes
  shift 2
  # The token goes through a file descriptor. On the command line others could see it.
  answer="$(curl -sS -X "$method" -H @<(printf 'Authorization: Bearer %s\n' "$token") \
    -w '\n%{http_code}' "$@" "$address")" || complete=no
  status="${answer##*$'\n'}"
  answer="${answer%$'\n'*}"
  if [ "${status:0:1}" != 2 ]; then
    echo "$method ${address#https://}: HTTP $status" >&2
    jq -r '.error.message // .' <<<"$answer" >&2 2>/dev/null || echo "$answer" >&2
    return 1
  fi
  [ "$complete" = yes ] || { echo "$method ${address#https://}: the answer is not complete." >&2; return 1; }
  printf '%s' "$answer"
}

json='Content-Type: application/json'
token="$(gcloud auth print-access-token)" ||
  fail "The login has expired: gcloud auth login --configuration=$CLOUDSDK_ACTIVE_CONFIG_NAME"
token="$(call POST "https://iamcredentials.googleapis.com/v1/projects/-/serviceAccounts/$KARIDA_MESH_PLAY_SERVICE_ACCOUNT:generateAccessToken" \
  -H "$json" -d '{"scope":["https://www.googleapis.com/auth/androidpublisher"],"lifetime":"1800s"}' |
  jq -r '.accessToken // empty')" || token=""
[ -n "$token" ] || fail "No token for the service account."

# Google collects changes in an "edit". Nothing counts until it is committed, and it is dropped
# when this script ends early.
edit="$(call POST "$google/$app/edits" -H "$json" -d '{}' | jq -r '.id // empty')" || edit=""
[ -n "$edit" ] || fail "Google Play did not open an edit."
trap 'call DELETE "$google/$app/edits/$edit" >/dev/null 2>&1 || true' EXIT
now="$(call GET "$google/$app/edits/$edit/tracks/$track")"
[ "$(jq -r '.track? // empty' <<<"$now" 2>/dev/null)" = "$track" ] ||
  fail "Google Play gave no usable answer about the $track test. Nothing was changed."

show() { # track
  jq -r '.releases[]? | "\(.status)\t\(.name // "no name")\tbuild \((.versionCodes // []) | join(", "))\tnotes \([.releaseNotes[]?.language] | join(", "))"' <<<"$1"
}

save() { # track; from here on it counts
  local others
  # Never save an empty list, and never put an older build over a newer one.
  jq -e '.releases | length > 0' <<<"$1" >/dev/null 2>&1 || fail "Nothing to save."
  others="$(jq -r --argjson build "$build" \
    '[.releases[]? | select(.status != "draft") | .versionCodes[]? | tonumber | select(. >= $build)] | join(", ")' <<<"$now")"
  [ -z "$others" ] || fail "Build $build is not newer than what is out already: $others."
  call PUT "$google/$app/edits/$edit/tracks/$track" -H "$json" -d "$1" >/dev/null
  call POST "$google/$app/edits/$edit:commit" -H 'Content-Length: 0' >/dev/null ||
    fail "Perhaps it was saved all the same. Look with tool/play_upload.sh --status."
  trap - EXIT
  show "$1"
}

case "$mode" in
  status)
    show "$now"
    ;;
  draft)
    echo "Uploading $bundle ..."
    sent="$(call POST "$google/upload/$app/edits/$edit/bundles?uploadType=media" \
      -H 'Content-Type: application/octet-stream' --data-binary "@$bundle")"
    [ "$(jq -r .versionCode <<<"$sent")" = "$build" ] ||
      fail "Google Play reads build $(jq -r .versionCode <<<"$sent"), pubspec.yaml says $build."
    [ "$(jq -r .sha256 <<<"$sent")" = "$(shasum -a 256 "$bundle" | cut -d' ' -f1)" ] ||
      fail "The bundle did not arrive complete."
    # An older draft is replaced. What the testers have stays in the list, or they would lose it.
    new="$(jq -c --arg name "${version%%+*} ($build)" --arg build "$build" \
      --arg en "$text_en" --arg ja "$text_ja" '{
        track,
        releases: ([{
          name: $name, versionCodes: [$build], status: "draft",
          releaseNotes: [{language: "en-US", text: $en}, {language: "ja-JP", text: $ja}]
        }] + [.releases[]? | select(.status != "draft")])
      }' <<<"$now")"
    save "$new"
    echo "Saved as a draft. Now check in Play Console that the bundle says \"Automatic protection is off\"."
    echo "Then: tool/play_upload.sh --publish-draft $build"
    ;;
  publish)
    new="$(jq -c --arg build "$build" '{
      track,
      releases: [.releases[]? | select(.status == "draft" and .versionCodes == [$build]) | .status = "completed"]
    }' <<<"$now")"
    [ "$(jq '.releases | length' <<<"$new")" = 1 ] || fail "There is no draft with build $build."
    save "$new"
    echo "The internal testers get build $build now."
    ;;
esac
