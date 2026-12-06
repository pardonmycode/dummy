#!/usr/bin/env bash
# Renders the golden images (test/goldens/images) on Linux, like CI, so they
# match there. Needs Docker; uses the Flutter version from ci.yml.
#
#   tool/update_goldens.sh          update the images
#   tool/update_goldens.sh --check  only compare
#
# The first run builds the image (a few minutes). Works on the current
# working tree, including uncommitted changes.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

version=$(grep -m1 "flutter-version:" .github/workflows/ci.yml | sed -E "s/.*'([^']+)'.*/\1/")
image="widgetly-flutter:$version"
if ! docker image inspect "$image" >/dev/null 2>&1; then
  docker build --platform linux/amd64 --build-arg FLUTTER_VERSION="$version" \
    -t "$image" tool/goldens
fi

update=true
[[ "${1:-}" == "--check" ]] && update=false

# Copy the project into the container, so its pub get does not overwrite
# .dart_tool on the host; only the images come back.
docker run --rm --platform linux/amd64 \
  -v "$PWD":/src \
  -v widgetly-pub-cache:/root/.pub-cache \
  -e UPDATE="$update" \
  "$image" bash -euo pipefail -c '
    mkdir /app
    tar -C /src --exclude=./.git --exclude=./.dart_tool --exclude=./build \
      --exclude=./backend --exclude=./ios/Pods --exclude=./macos/Pods -cf - . | tar -C /app -xf -
    cd /app
    flutter pub get >/dev/null
    if [[ "$UPDATE" == true ]]; then
      flutter test --tags golden --update-goldens
      rm -rf /src/test/goldens/images
      cp -r test/goldens/images /src/test/goldens/images
    else
      flutter test --tags golden
    fi
  '
