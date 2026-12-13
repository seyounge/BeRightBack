# Be Right Back

A native macOS screen saver with an animated rainbow Apple outline, a “Be right back.” heading, and a customizable subtitle. Plays offline.

![Preview](docs/preview.png)

## Download and install / 설치

[Download the latest release](https://github.com/seyounge/BeRightBack/releases/latest)

- **Apple Silicon · macOS 13 or later.** Intel builds are not included.
- Unzip `Be.Right.Back.saver.zip`, then double-click the `.saver` bundle and select it in macOS Screen Saver settings.
- To preview without installing, unzip `Be.Right.Back.Preview.app.zip` and open the app. Quit with Command+Q.
- Change or hide the subtitle in the screen saver’s Options sheet.
- 설치 파일을 압축 해제하고 `.saver`를 더블 클릭한 뒤 시스템 설정에서 선택하세요. 옵션에서 아래 문구를 변경할 수 있습니다.
- Extract outside Dropbox: file-provider metadata can interfere with bundle signature checks.

These builds are locally ad-hoc signed, **not Apple Developer ID notarized**. macOS may warn about downloaded apps. If you prefer, build from the source below.

## Build

Requires Xcode command-line tools on an Apple Silicon Mac.

```sh
./build.sh
```

Outputs the screen saver, preview app, and clean distribution ZIPs in `build/`.

## Validation

```sh
xcrun swift -swift-version 5 -framework ScreenSaver tests/LoadSaver.swift "build/Be Right Back.saver"
"build/Be Right Back Preview.app/Contents/MacOS/BRBPreview" --smoke-test
```

Verified bundle loading, preview and full-size initialization, configuration sheet creation, actual video playback, and 20 start/stop/resize cycles without duplicate view layers. Distribution ZIPs were extracted and their signatures verified. Activation inside the macOS system screen-saver host has not yet been manually validated.

## Credits and license

Inspired by memories of the “Be right back” screen saver shared on the Korean Back to the Mac blog. This has **not** been confirmed to be that original download.

The animation comes from [Eskils/BeRightBackSaver](https://github.com/Eskils/BeRightBackSaver) by Eskil Gjerde Sviggum (2021). Its MIT notice is preserved in `Resources/Upstream-LICENSE.txt` and embedded in both bundles. Playback, layout, settings, and preview code were rewritten in Swift.

Code is distributed under the MIT license. Apple names and logos belong to Apple; this is an independent project and is not affiliated with or endorsed by Apple.
