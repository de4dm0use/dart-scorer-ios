# Dart Scorer iOS

A separate native iOS camera darts scorer, inspired by the publicly documented workflow in [Leuphana-Minor-AI/Dart_Scorer](https://github.com/Leuphana-Minor-AI/Dart_Scorer).

## Current status

This is the native iOS foundation, not a finished automatic scorer yet.

- SwiftUI app shell
- Native X01 rules engine (301/501/701, 1–4 players, bust and double-out)
- WDF-style board-coordinate scoring geometry
- AVFoundation camera preview
- GitHub Actions simulator build

## Important model licensing

The upstream project's README identifies its default Dart-Sense weights as CC BY-NC 4.0 and says they are not redistributed. Those weights are intentionally not included here. The detection model will be a separate, replaceable component; only weights with compatible redistribution rights or weights trained for this project will be bundled.

The upstream README also references Ultralytics YOLO (AGPL-3.0). This project does not copy upstream source files or model weights. It implements its own native app and scoring foundation.

## Build

Open `DartScorer.xcodeproj` in Xcode, or generate it from `project.yml` using XcodeGen:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project DartScorer.xcodeproj -scheme DartScorer -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build
```

Camera access requires a physical iPhone. The simulator can build the app but cannot validate real dart detection.

## Planned pipeline

1. AVFoundation captures frames.
2. A replaceable on-device Core ML detector returns board calibration points and dart-tip candidates.
3. Board calibration maps image coordinates into millimetres.
4. Multi-frame tracking confirms a dart before scoring it and suppresses persistent false positives.
5. The X01 engine applies bust, finish, legs and undo rules.

No automatic detection accuracy is claimed until a model is integrated and tested against real board footage.
