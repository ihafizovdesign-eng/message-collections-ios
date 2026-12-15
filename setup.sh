#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
here=$PWD
base=4334a025cfdfcbf10ed5d98d5f07914797e7c19f
src=../Telegram-iOS
if [[ ! -e "$src" ]]; then
    git init "$src"
    git -C "$src" remote add origin https://github.com/TelegramMessenger/Telegram-iOS.git
    git -C "$src" fetch --depth 1 origin "$base"
    git -C "$src" checkout --detach FETCH_HEAD
fi
[[ "$(git -C "$src" rev-parse HEAD)" == "$base" ]] || { echo "Expected Telegram-iOS at $base. Use a separate directory."; exit 1; }
git -C "$src" apply --check --whitespace=error "$here/collections.patch"
git -C "$src" submodule update --init --recursive --jobs 4
mkdir -p tools/dist
file=bazel-9.2.0-darwin-arm64
if [[ ! -f "tools/$file" ]]; then
    curl -fL --retry 2 "https://github.com/bazelbuild/bazel/releases/download/9.2.0/$file" -o "tools/$file.download"
    echo "dd466352a3e4d3581b8898740ee1ff208866ccbe25f8d367c5dcb950219587e6  tools/$file.download" | shasum -a 256 -c -
    mv "tools/$file.download" "tools/$file"
fi
chmod +x "tools/$file"
git -C "$src" apply --whitespace=error "$here/collections.patch"
