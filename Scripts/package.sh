#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

xcodebuild \
  -project CommandForJapanese.xcodeproj \
  -scheme CommandForJapanese \
  -configuration Release \
  -derivedDataPath .build \
  build

app_path=".build/Build/Products/Release/CommandForJapanese.app"
version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$app_path/Contents/Info.plist")
build=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$app_path/Contents/Info.plist")
name="CommandForJapanese-${version}-${build}"

mkdir -p dist
rm -f "dist/${name}.zip" "dist/${name}.dmg"

# zip は Finder で展開しても実行属性やシンボリックリンクを保つ ditto を使う
ditto -c -k --keepParent "$app_path" "dist/${name}.zip"

staging_dir=$(mktemp -d)
trap 'rm -rf "$staging_dir"' EXIT
cp -R "$app_path" "$staging_dir/"
ln -s /Applications "$staging_dir/Applications"

hdiutil create \
  -volname "$name" \
  -srcfolder "$staging_dir" \
  -ov \
  -format UDZO \
  "dist/${name}.dmg"

echo "Created:"
echo "  dist/${name}.zip"
echo "  dist/${name}.dmg"
