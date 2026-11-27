#!/usr/bin/env bash
# Build the scaffolded app, run its package tests, then lint when the tools exist.
# Usage: verify.sh <project-root> [--skip-tests] [--skip-lint]

set -uo pipefail

ROOT="${1:-}"
if [[ -z "$ROOT" || ! -d "$ROOT" ]]; then
    echo "usage: verify.sh <project-root> [--skip-tests] [--skip-lint]" >&2
    exit 2
fi
ROOT="$(cd "$ROOT" && pwd)"
shift

SKIP_TESTS=0
SKIP_LINT=0
for arg in "$@"; do
    case "$arg" in
        --skip-tests) SKIP_TESTS=1 ;;
        --skip-lint) SKIP_LINT=1 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

PROJECT_PATH="$(find "$ROOT" -maxdepth 1 -name '*.xcodeproj' | head -1)"
if [[ -z "$PROJECT_PATH" ]]; then
    echo "error: no .xcodeproj at the top level of $ROOT" >&2
    exit 2
fi
SCHEME="$(basename "$PROJECT_PATH" .xcodeproj)"
PACKAGE_DIR="$(find "$ROOT/Packages" -maxdepth 1 -mindepth 1 -type d 2>/dev/null | head -1)"
KIT="$(basename "${PACKAGE_DIR:-}")"

# Package tests need a concrete simulator: a name-only destination resolves against the
# latest runtime, where that model may not exist. Resolve the first available iPhone UDID.
simulator_id() {
    if command -v python3 >/dev/null 2>&1; then
        xcrun simctl list devices available --json 2>/dev/null | python3 -c '
import json, sys
try:
    devices = json.load(sys.stdin)["devices"]
except Exception:
    raise SystemExit(0)
for runtime in sorted(devices, reverse=True):
    for device in devices[runtime]:
        if device.get("isAvailable") and device.get("name", "").startswith("iPhone"):
            print(device["udid"])
            raise SystemExit(0)
' 2>/dev/null
        return
    fi
    xcrun simctl list devices available 2>/dev/null \
        | grep -E '^\s+iPhone' \
        | head -1 \
        | sed -E 's/.*\(([0-9A-Fa-f-]{36})\).*/\1/'
}

SIM_ID="$(simulator_id)"

FAILED=0
SKIPPED=0
LOG="$(mktemp -t ios-app-skeleton)"
trap 'rm -f "$LOG"' EXIT

step() {
    local name="$1"
    shift
    printf '%-12s ... ' "$name"
    if "$@" >"$LOG" 2>&1; then
        echo "ok"
    else
        echo "FAILED"
        echo "----- $name (last 40 lines) -----"
        tail -40 "$LOG"
        echo "---------------------------------"
        FAILED=1
    fi
}

run_tests() {
    ( cd "$PACKAGE_DIR" && xcodebuild test -scheme "$KIT" -destination "platform=iOS Simulator,id=$SIM_ID" )
}

echo "project   $PROJECT_PATH"
echo "scheme    $SCHEME"
echo "package   ${KIT:-<none>}"
echo

step build xcodebuild -project "$PROJECT_PATH" -scheme "$SCHEME" \
    -destination 'generic/platform=iOS Simulator' build

if [[ "$SKIP_TESTS" -eq 0 && -n "$KIT" ]]; then
    if [[ -n "$SIM_ID" ]]; then
        echo "device    $SIM_ID"
        step tests run_tests
    else
        echo "tests       skipped (no iPhone simulator installed)"
        SKIPPED=1
    fi
fi

if [[ "$SKIP_LINT" -eq 0 ]]; then
    if command -v swiftlint >/dev/null 2>&1; then
        step_swiftlint() { ( cd "$ROOT" && swiftlint --strict --quiet ); }
        step swiftlint step_swiftlint
    else
        echo "swiftlint   skipped (not installed)"
    fi
    if command -v swiftformat >/dev/null 2>&1; then
        step_swiftformat() { ( cd "$ROOT" && swiftformat --lint . ); }
        step swiftformat step_swiftformat
    else
        echo "swiftformat skipped (not installed)"
    fi
fi

echo
if [[ "$FAILED" -eq 0 ]]; then
    if [[ "$SKIPPED" -eq 1 ]]; then
        echo "result    PASS (tests skipped)"
    else
        echo "result    PASS"
    fi
    exit 0
fi
echo "result    FAIL"
exit 1
