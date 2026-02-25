#!/usr/bin/env bash
set -euo pipefail

REPO="ernestchuang/biblos-melete"
APP_NAME="Bible Reading Plan"
API="https://api.github.com/repos/$REPO/releases/latest"

# Detect OS and architecture
OS="$(uname -s)"
ARCH="$(uname -m)"

echo "Detecting platform: $OS $ARCH"

# Get latest release version from GitHub API (public repo, no auth needed)
VERSION="$(curl -sL "$API" | grep '"tag_name"' | head -1 | sed 's/.*"v\([^"]*\)".*/\1/')"
if [ -z "$VERSION" ]; then
  echo "Error: Failed to fetch latest release. Check https://github.com/$REPO/releases"
  exit 1
fi
echo "Latest release: v$VERSION"

BASE_URL="https://github.com/$REPO/releases/download/v$VERSION"

download() {
  local url="$1" dest="$2"
  echo "Downloading $(basename "$dest")..."
  curl -sL --fail -o "$dest" "$url" || { echo "Download failed: $url"; exit 1; }
}

case "$OS" in
  Darwin)
    case "$ARCH" in
      arm64) ASSET="Bible.Reading.Plan_${VERSION}_aarch64.dmg" ;;
      x86_64) ASSET="Bible.Reading.Plan_${VERSION}_x64.dmg" ;;
      *) echo "Unsupported Mac architecture: $ARCH"; exit 1 ;;
    esac

    TMPDIR="$(mktemp -d)"
    DMG="$TMPDIR/$ASSET"
    download "$BASE_URL/$ASSET" "$DMG"

    echo "Mounting DMG..."
    MOUNT="$(hdiutil attach "$DMG" -nobrowse | grep '/Volumes' | awk -F'\t' '{print $NF}')"

    echo "Installing to /Applications..."
    [ -d "/Applications/${APP_NAME}.app" ] && rm -rf "/Applications/${APP_NAME}.app"
    cp -R "$MOUNT/${APP_NAME}.app" /Applications/

    echo "Unmounting..."
    hdiutil detach "$MOUNT" -quiet

    # Clear extended attributes so macOS doesn't block unsigned app
    echo "Clearing extended attributes..."
    xattr -cr "/Applications/${APP_NAME}.app"

    rm -rf "$TMPDIR"
    echo "Installed ${APP_NAME} ${VERSION} to /Applications"
    echo ""
    echo "To launch: open '/Applications/${APP_NAME}.app'"
    ;;

  Linux)
    if command -v dpkg &>/dev/null; then
      ASSET="Bible.Reading.Plan_${VERSION}_amd64.deb"
      TMPDIR="$(mktemp -d)"
      DEB="$TMPDIR/$ASSET"
      download "$BASE_URL/$ASSET" "$DEB"
      echo "Installing (requires sudo)..."
      sudo dpkg -i "$DEB" || sudo apt-get install -f -y
      rm -rf "$TMPDIR"
      echo "Installed ${APP_NAME} ${VERSION}"

    elif command -v rpm &>/dev/null; then
      ASSET="Bible.Reading.Plan-${VERSION}-1.x86_64.rpm"
      TMPDIR="$(mktemp -d)"
      RPM="$TMPDIR/$ASSET"
      download "$BASE_URL/$ASSET" "$RPM"
      echo "Installing (requires sudo)..."
      sudo rpm -U --force "$RPM"
      rm -rf "$TMPDIR"
      echo "Installed ${APP_NAME} ${VERSION}"

    else
      ASSET="Bible.Reading.Plan_${VERSION}_amd64.AppImage"
      DEST="$HOME/.local/bin/bible-reading-plan.AppImage"
      mkdir -p "$HOME/.local/bin"
      download "$BASE_URL/$ASSET" "$DEST"
      chmod +x "$DEST"
      echo "Installed to $DEST"
      echo "Run with: bible-reading-plan.AppImage"
    fi
    ;;

  *)
    echo "Unsupported OS: $OS"
    echo "Download the Windows installer manually from:"
    echo "  https://github.com/$REPO/releases/latest"
    exit 1
    ;;
esac

echo "Done!"
