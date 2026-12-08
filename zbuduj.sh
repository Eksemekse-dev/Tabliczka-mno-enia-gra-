#!/bin/bash
# Buduje Tabliczka.ipa na Macu. Użycie: bash zbuduj.sh
set -euo pipefail
cd "$(dirname "$0")"

if ! xcodebuild -version >/dev/null 2>&1; then
  echo "Brak Xcode. Zainstaluj go z App Store, otwórz raz, a potem wpisz:"
  echo "  sudo xcode-select -s /Applications/Xcode.app"
  exit 1
fi
major=$(xcodebuild -version | awk 'NR==1 {split($2, v, "."); print v[1]}')
if [ "$major" -lt 26 ]; then
  echo "Potrzebny Xcode 26 lub nowszy (masz $major)."
  exit 1
fi

XCODEGEN=$(command -v xcodegen || true)
if [ -z "$XCODEGEN" ]; then
  echo "Pobieram XcodeGen..."
  mkdir -p build/tools
  curl -fsSL -o build/tools/xcodegen.zip https://github.com/yonaskolb/XcodeGen/releases/latest/download/xcodegen.zip
  unzip -qo build/tools/xcodegen.zip -d build/tools
  XCODEGEN=build/tools/xcodegen/bin/xcodegen
fi

"$XCODEGEN" generate
xcodebuild -project Tabliczka.xcodeproj -scheme Tabliczka \
  -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath build -quiet \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  build

rm -rf Payload Tabliczka.ipa
mkdir Payload
cp -R build/Build/Products/Release-iphoneos/Tabliczka.app Payload/
zip -qry Tabliczka.ipa Payload
rm -rf Payload
echo "GOTOWE: $PWD/Tabliczka.ipa"
open -R Tabliczka.ipa
