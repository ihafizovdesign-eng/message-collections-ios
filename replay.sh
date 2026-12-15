#!/bin/bash
set -euo pipefail
device="${1:-booted}"
xcrun simctl launch --terminate-running-process "$device" org.shumdemo.Telegram -CollectionsReplay
