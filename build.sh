#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SAVER="build/Be Right Back.saver"
PREVIEW="build/Be Right Back Preview.app"
mkdir -p "$SAVER/Contents/MacOS" "$SAVER/Contents/Resources" "$PREVIEW/Contents/MacOS" "$PREVIEW/Contents/Resources"
for BUNDLE in "$SAVER" "$PREVIEW"; do
 cp Resources/apple-outline.mp4 "$BUNDLE/Contents/Resources/apple-outline.mp4"
 cp Resources/Upstream-LICENSE.txt "$BUNDLE/Contents/Resources/Upstream-LICENSE.txt"
done
xcrun swiftc -swift-version 5 -O -emit-library -module-name BeRightBack -target arm64-apple-macosx13.0 -framework AppKit -framework ScreenSaver -framework AVFoundation Sources/BeRightBack.swift -o "$SAVER/Contents/MacOS/BeRightBack"
xcrun swiftc -swift-version 5 -O -module-name BRBPreview -target arm64-apple-macosx13.0 -framework AppKit -framework ScreenSaver -framework AVFoundation Sources/BeRightBack.swift Sources/Preview.swift -o "$PREVIEW/Contents/MacOS/BRBPreview"
python3 - <<'PY'
import plistlib
from pathlib import Path
for name,exe,kind,ident in [('Be Right Back.saver','BeRightBack','BNDL','local.bestcomm.BeRightBack'),('Be Right Back Preview.app','BRBPreview','APPL','local.bestcomm.BeRightBackPreview')]:
 d=dict(CFBundleExecutable=exe,CFBundleIdentifier=ident,CFBundleName=name.split('.')[0],CFBundlePackageType=kind,CFBundleShortVersionString='1.0',CFBundleVersion='1',LSMinimumSystemVersion='13.0',NSHighResolutionCapable=True)
 if kind=='BNDL':d['NSPrincipalClass']='BRBScreenSaverView'
 with open(Path('build')/name/'Contents/Info.plist','wb') as f:plistlib.dump(d,f)
PY
xattr -cr "$SAVER" "$PREVIEW"
STAGE=$(mktemp -d /tmp/brb-package.XXXXXX)
trap 'rm -rf "$STAGE"' EXIT
for BUNDLE in "$SAVER" "$PREVIEW"; do
 NAME=$(basename "$BUNDLE")
 ditto --norsrc "$BUNDLE" "$STAGE/$NAME"
 xattr -cr "$STAGE/$NAME"
 codesign --force --sign - "$STAGE/$NAME"
 codesign --verify --deep --strict "$STAGE/$NAME"
 ditto -c -k --norsrc --keepParent "$STAGE/$NAME" "build/$NAME.zip"
done
printf '\nBuilt screen saver and preview app.\n'
