#!/bin/bash
# Install only our simulator build. Never touch a production bundle.
set -euo pipefail
cd "$(dirname "$0")"
device="${1:-booted}"
artifact="../Telegram-iOS/bazel-bin/Telegram/Telegram.ipa"
if [[ ! -f "$artifact" ]]; then
    echo "Нет $artifact. Сначала соберите Telegram для симулятора." >&2
    exit 1
fi
mkdir -p run
stage=$(mktemp -d "$PWD/run/install.XXXXXXXX")
ditto -x -k "$artifact" "$stage"
app="$stage/Payload/Telegram.app"
bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
expected=$(plutil -extract bundle_id raw -o - simulator.json)
[[ "$bundle" == "$expected" && "$bundle" == org.shumdemo.* ]] || { echo "Неожиданный bundle ID: $bundle"; exit 1; }
xcrun simctl bootstatus "$device" -b
# Bazel's IPA gives binaries a fixed timestamp. Force simctl to replace
# same-size binaries when an incremental rebuild reuses the build number.
ui="Frameworks/TelegramUIFramework.framework/TelegramUIFramework"
test -f "$app/$ui" && test -f "$app/Telegram" || exit 1
touch "$app/$ui" "$app/Telegram"
xcrun simctl terminate "$device" "$bundle" 2>/dev/null || true
xcrun simctl install "$device" "$app"
installed=$(xcrun simctl get_app_container "$device" "$bundle" app)
if ! cmp -s "$app/$ui" "$installed/$ui"; then
    echo "В симуляторе осталась другая версия TelegramUIFramework." >&2
    exit 1
fi
xcrun simctl launch --terminate-running-process "$device" "$bundle"
