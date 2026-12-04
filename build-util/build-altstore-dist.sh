#!/bin/bash

# Configuration
CONFIG_FILE="../OnionBrowser/version.h"
CHANGELOG_FILE="../CHANGELOG.md"
PROJECT_NAME="OnionBrowser"
BUILD_DIR="../build"
DEST_DIR="$HOME/Desktop"

BASE=$(dirname "$0")
cd "$BASE"


# More configuration from $CONFIG_FILE
get_cfg() {
    grep "#define $1 " "$CONFIG_FILE" | awk '{print $NF}'
}

VERSION=$(get_cfg "OBBundleShortVersionString")
BUILD_VERSION=$(get_cfg "OBBundleVersion")

if [ -z "$VERSION" ]; then
    echo "- Error: VERSION not found in $CONFIG_FILE";
    exit 1
fi


# Derived paths
PAYLOAD_DIR="$BUILD_DIR/Payload"
ZIP_NAME="$PROJECT_NAME.ipa"
IPA_PATH="$DEST_DIR/$ZIP_NAME"

echo "- Searching for latest archive…"
# Search recursively in the Xcode Archives folder for anything matching "OnionBrowser*.xcarchive"
# stat -f %m gets the modification time, sort -rn sorts numerically reverse, head -1 gets the newest
LATEST_ARCHIVE=$(find "$HOME/Library/Developer/Xcode/Archives" -name "${PROJECT_NAME}*.xcarchive" -print0 | xargs -0 stat -f "%m %N" | sort -rn | head -1 | cut -f2- -d' ')

if [ -z "$LATEST_ARCHIVE" ]; then
    echo "- Error: No .xcarchive found for $PROJECT_NAME in ~/Library/Developer/Xcode/Archives"
    exit 1
fi

APP_PATH=$(find "$LATEST_ARCHIVE" -name "$PROJECT_NAME.app" -type d)

if [ -z "$APP_PATH" ]; then
    echo "- Error: Could not find $PROJECT_NAME.app inside the archive."
    exit 1
fi

echo "- Found latest archive: $APP_PATH"

echo "- Prepare build environment…"

rm -rf "$BUILD_DIR"
mkdir -p "$PAYLOAD_DIR"

cp -a "$APP_PATH" "$PAYLOAD_DIR/"

echo "- Stripping code signature…"

codesign --remove-signature "$PAYLOAD_DIR/$PROJECT_NAME.app"
rm -f "$PAYLOAD_DIR/$PROJECT_NAME.app/embedded.mobileprovision"

echo "- Prepare IPA…"

cd "$BUILD_DIR"
zip -r -9 "$ZIP_NAME" "Payload"

mv "$ZIP_NAME" "$DEST_DIR"

TIMESTAMP=$(date -u +"%Y-%m-%d")

# Extract specific version from Markdown Changelog
# Logic: Find the line starting with ## VERSION, then print everything
# until the next line starting with ## (or end of file).
CHANGELOG=$(awk "/^## $VERSION$/ {flag=1; next} /^## / {flag=0} flag" "$CHANGELOG_FILE" | \
            sed 's/^[[:space:]]*//' | \
            sed 's/"/\\"/g' | \
            awk '{printf "%s\\n", $0}' | \
            sed 's/\\n$//')

# Fallback if no changelog entry was found for this version
if [ -z "$CHANGELOG" ]; then
    CHANGELOG="No release notes provided for this version."
fi

FILE_SIZE=$(stat -f%z "$IPA_PATH")

echo "------------------------------------------------------------------"
echo "COPY THIS INTO source.json:"
echo "------------------------------------------------------------------"
cat <<EOF
                {
                    "version": "$VERSION",
                    "buildVersion": "$BUILD_VERSION",
                    "date": "$TIMESTAMP",
                    "localizedDescription": "$CHANGELOG",
                    "downloadURL": "https://github.com/OnionBrowser/OnionBrowser/releases/download/v$VERSION/$ZIP_NAME",
                    "size": $FILE_SIZE
                }
EOF
echo "------------------------------------------------------------------"


echo "- Done. IPA ready at: '$IPA_PATH'"
