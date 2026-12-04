#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

version="${1:-}"
build="${2:-}"
version_pattern='^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
if [[ ! "$version" =~ $version_pattern || ! "$build" =~ ^[1-9][0-9]*$ ]]; then
  echo "usage: bash Scripts/package-release.sh MAJOR.MINOR.PATCH BUILD_NUMBER" >&2
  exit 1
fi
if [[ -n "$(git status --porcelain)" ]]; then
  echo "package releases from a clean checkout so the source archive matches the app" >&2
  exit 1
fi

bash Scripts/check-toolchain.sh
python3 Scripts/check-gifski-notices.py

mkdir -p .build
work="$(mktemp -d "$PWD/.build/release-$version.XXXXXXXX")"
mkdir -p "$work/image" "$work/assets" "$work/source"
name="gifferent-$version"
commit="$(git rev-parse HEAD)"

xcodebuild -project gifferent.xcodeproj -scheme gifferent -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath "$work/DerivedData" \
  ARCHS='arm64 x86_64' ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO \
  MARKETING_VERSION="$version" \
  CURRENT_PROJECT_VERSION="$build" build | tee "$work/build.log"

app="$work/image/gifferent.app"
ditto "$work/DerivedData/Build/Products/Release/gifferent.app" "$app"
helper="$app/Contents/MacOS/gifski"
for executable in "$app/Contents/MacOS/gifferent" "$helper"; do
  architectures="$(lipo -archs "$executable")"
  if [[ "$architectures" != "x86_64 arm64" && "$architectures" != "arm64 x86_64" ]]; then
    echo "expected a universal executable at $executable, found $architectures" >&2
    exit 1
  fi
done
[[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")" == "$version" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleVersion' "$app/Contents/Info.plist")" == "$build" ]]
cmp Vendor/Gifski-1.34.0/gifski "$helper"
diff -qr ThirdPartyNotices/Gifski-1.34.0 "$app/Contents/Resources/Gifski-1.34.0"
codesign --force --sign - "$helper"
codesign --force --sign - "$app"
codesign --verify --deep --strict --verbose=2 "$app"
[[ "$("$helper" --version)" == "gifski 1.34.0" ]]

python3 -m venv "$work/dmg-venv"
"$work/dmg-venv/bin/python" -m pip install -r Scripts/dmg-requirements.txt
"$work/dmg-venv/bin/dmgbuild" -s Scripts/dmg-settings.py \
  -D "app=$app" gifferent "$work/assets/$name.dmg"
hdiutil verify "$work/assets/$name.dmg"

git archive --prefix=gifferent/ "$commit" | tar -xf - -C "$work/source"
bash Scripts/build-gifski.sh --source-only "$work/source/gifski"
(
  cd "$work/source/gifski"
  mkdir -p .cargo
  cargo +1.85.0 vendor --locked vendor > .cargo/config.toml
)

{
  printf 'commit: %s\nversion: %s\nbuild: %s\n' "$commit" "$version" "$build"
  xcodebuild -version
  printf 'gifski source: '
  git -C "$work/source/gifski" rev-parse HEAD
} > "$work/source/build-info.txt"
tar --exclude=.git -czf "$work/assets/$name-source.tar.gz" -C "$work/source" .
(
  cd "$work/assets"
  shasum -a 256 "$name.dmg" "$name-source.tar.gz" > SHA256SUMS.txt
)
printf 'release assets: %s\n' "$work/assets"
if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  printf 'assets=%s\n' "$work/assets" >> "$GITHUB_OUTPUT"
fi
