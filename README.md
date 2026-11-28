# Flutter Animation Under the Hood: Bouncing Box to 3D Cube

<img src="docs/cube.gif" width="270" align="right" alt="The finished 3D cube bouncing around the screen">

A spinning 3D cube that flies across the screen and bounces off every edge, built from
six ordinary Flutter `Container`s, one `Stack` and a few `Transform`s. No game engine,
no OpenGL, no animation package.

We build it in stages. First, a flat box driven by a raw `Ticker`: we measure delta time
(`dt`) every frame, move the box by `velocity * dt` and bounce it off the walls with
`abs()`. Then we spin a card with a `Matrix4`. Finally, six faces fold into a cube that
tumbles in 3D.

From the **CodeRenderStudio** YouTube channel.

## Stages

| Stage | File | What it shows | Video |
|---|---|---|---|
| 1 | [`lib/stage1_bouncing_box.dart`](lib/stage1_bouncing_box.dart) | A flat box on a raw `Ticker`: delta time, `velocity * dt`, wall bounce with `abs()`, `LayoutBuilder` for the screen size | Part 2 *(link coming soon)* |
| 2 | [`lib/stage2_spinning_card.dart`](lib/stage2_spinning_card.dart) | The box becomes a card that spins with `Matrix4` | Next video *(coming soon)* |
| 3 | [`lib/stage3_cube.dart`](lib/stage3_cube.dart) | Six faces in a `Stack` form a 3D cube that tumbles and bounces | Next video *(coming soon)* |

The code in `stage1_bouncing_box.dart` is exactly the code shown on screen in the video.

## Requirements (tested with)

| Tool | Version |
|---|---|
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Gradle | 9.5.0 |
| Android Gradle Plugin | 9.3.1 |
| Kotlin | 2.4.20 |
| Java (JDK) | 17 |
| Android | min SDK 24 (Android 7.0), target SDK 36 |

If your Flutter is newer or older and the Android build complains about the Gradle or plugin
version, run `flutter create .` inside this folder. It refreshes the Android build files for your
Flutter version and leaves the code in `lib/` alone.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) installed.

```bash
flutter pub get
flutter run --dart-define=STAGE=1   # bouncing box
flutter run --dart-define=STAGE=2   # spinning card
flutter run --dart-define=STAGE=3   # 3D cube (the default)
```

Add `--release` for the smoothest animation.

Each stage file is self-contained: it only imports Flutter (and `vector_math` for the cube),
never another stage. You can copy a single file into your own project, or paste it into
[DartPad](https://dartpad.dev) with a small `main()`:

```dart
void main() => runApp(const MaterialApp(home: Stage1BouncingBox()));
```

`lib/main.dart` only picks which stage to show and hides the system bars for clean screen recordings.

## License

[MIT](LICENSE): use it, change it, learn from it.
