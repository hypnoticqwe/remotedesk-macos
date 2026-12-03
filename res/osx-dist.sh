#!/usr/bin/env bash
set -euo pipefail

APP_NAME="RemoteDesk"
DMG_NAME="remotedesk-$VERSION.dmg"
APP_PATH="./flutter/build/macos/Build/Products/Release/${APP_NAME}.app"

echo "$MACOS_CODESIGN_IDENTITY"
cargo install flutter_rust_bridge_codegen --version 1.80.1 --features uuid --locked
(cd flutter && flutter pub get)
~/.cargo/bin/flutter_rust_bridge_codegen --rust-input ./src/flutter_ffi.rs --dart-output ./flutter/lib/generated_bridge.dart --c-output ./flutter/macos/Runner/bridge_generated.h
./build.py --flutter
rm -f "$DMG_NAME"
# security find-identity -v
codesign --force --options runtime -s "$MACOS_CODESIGN_IDENTITY" --deep --strict "$APP_PATH" -vvv
create-dmg --icon "${APP_NAME}.app" 200 190 --hide-extension "${APP_NAME}.app" --window-size 800 400 --app-drop-link 600 185 "$DMG_NAME" "$APP_PATH"
codesign --force --options runtime -s "$MACOS_CODESIGN_IDENTITY" --deep --strict "$DMG_NAME" -vvv
# notarize the "$DMG_NAME"
rcodesign notary-submit --api-key-path ~/.p12/api-key.json --staple "$DMG_NAME"
