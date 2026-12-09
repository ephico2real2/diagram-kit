#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
# This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
# distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
# Sets Auto-Lock to Never on a dedicated test iPhone or iPad with a UI test that drives Settings, so that a long run
# never meets a locked device. Run it only on a device whose owner said in chat that it may stay awake.
#
# Usage: ios-autolock-never.sh --device <UDID> --team-id <team> --host-bundle <id> --runner-bundle <id> --out <dir>
#        [--wait]
#   --host-bundle, --runner-bundle  bundle ids that the team signs already, for example those of the app's test
#                                   build and of its UI test target. The host replaces that test build on the device.
#   --wait                          wait for the owner to unlock the device, instead of exit 3.
# Exit: 0 Auto-Lock reads Never, 1 the test failed, 2 a wrong call or a missing tool, 3 the device is locked.
# Before the first run, the owner turns on Settings > Developer > Enable UI Automation. Without it the runner stops
# with "Timed out while enabling automation mode."
set -euo pipefail

die() { local code=$1; shift; printf '%s ios-autolock-never: %s\n' "$(date -u +%H:%M:%SZ)" "$*" >&2; exit "$code"; }
log() { printf '%s ios-autolock-never: %s\n' "$(date -u +%H:%M:%SZ)" "$*"; }
here=$(cd "$(dirname "$0")" && pwd)

device='' team='' host='' runner='' out='' wait=0
while (($#)); do
  case "$1" in
    --device) device=$2; shift 2 ;;
    --team-id) team=$2; shift 2 ;;
    --host-bundle) host=$2; shift 2 ;;
    --runner-bundle) runner=$2; shift 2 ;;
    --out) out=$2; shift 2 ;;
    --wait) wait=1; shift ;;
    *) die 2 "unknown argument $1" ;;
  esac
done
for pair in device:device team:team-id host:host-bundle runner:runner-bundle out:out; do
  name=${pair%%:*}; [[ -n "${!name}" ]] || die 2 "--${pair#*:} is required"
done
command -v xcrun >/dev/null || die 2 "xcrun not found: this needs macOS with Xcode"
command -v xcodegen >/dev/null || die 2 "xcodegen not found: brew install xcodegen"

unlocked() { xcrun devicectl device info lockState --device "$device" 2>/dev/null | grep -q 'passcodeRequired: false'; }
if ! unlocked; then
  ((wait)) || die 3 "the device is locked or cannot be reached; the owner unlocks it"
  log "waiting for the owner to unlock the device"
  until unlocked; do sleep 10; done
fi

mkdir -p "$out"; out=$(cd "$out" && pwd)
work="$out/project"; rm -rf "$work"; mkdir -p "$work"
cp -R "$here/ios-autolock/." "$work/"
HOST_BUNDLE=$host RUNNER_BUNDLE=$runner xcodegen generate --quiet --spec "$work/project.yml" --project "$work"
rm -rf "$out/result.xcresult"
log "running AutoLockNeverTests; do not touch the device for one minute"
status=0
xcodebuild test -project "$work/AutoLock.xcodeproj" -scheme AutoLock -destination "id=$device" \
  -derivedDataPath "$out/build" -resultBundlePath "$out/result.xcresult" -allowProvisioningUpdates \
  DEVELOPMENT_TEAM="$team" > "$out/test.log" 2>&1 || status=$?
if ((status == 0)); then log "Auto-Lock reads Never"; exit 0; fi
grep -q 'enabling automation mode' "$out/test.log" \
  && die 1 "UI automation is off: the owner turns on Settings > Developer > Enable UI Automation"
die 1 "the test failed; read $out/test.log"
