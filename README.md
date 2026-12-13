# ForYou Recorder

[![Latest release](https://img.shields.io/github/v/release/rezkyrevansyah/foryou-recorder?label=release)](https://github.com/rezkyrevansyah/foryou-recorder/releases/latest)
[![CI](https://github.com/rezkyrevansyah/foryou-recorder/actions/workflows/ci.yml/badge.svg)](https://github.com/rezkyrevansyah/foryou-recorder/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
![Android 8.0+](https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white)
![APK size](https://img.shields.io/badge/APK-~17%20MB-blue)
![No internet permission](https://img.shields.io/badge/permission-no%20INTERNET-success)

**A free, lightweight Android screen recorder with a clear choice of audio source: internal sound, microphone, or no audio.**
No ads, no account, no analytics, no cloud. Your recordings never leave your phone unless you share them yourself.

English | [Bahasa Indonesia](README.id.md)

<p align="center">
  <img src="docs/images/en/home.png" width="22%" alt="Home screen with audio source choice">
  <img src="docs/images/en/recording.png" width="22%" alt="Recording in progress with pause and stop">
  <img src="docs/images/en/preview.png" width="22%" alt="Preview with save to gallery, share, and delete">
  <img src="docs/images/en/settings.png" width="22%" alt="Settings for quality, countdown, and language">
</p>

## Download

Get the latest APK from the [Releases page](https://github.com/rezkyrevansyah/foryou-recorder/releases/latest).

| Your device | File |
| - | - |
| Most phones made after 2017 | `ForYouRecorder-<version>-arm64-v8a.apk` |
| Older 32-bit phones | `ForYouRecorder-<version>-armeabi-v7a.apk` |
| Emulators and some Chromebooks | `ForYouRecorder-<version>-x86_64.apk` |

You may need to allow installs from your browser or file manager ("Install unknown apps"). Android 8.0 or newer is required.

### Verify your download

Every release ships a `SHA256SUMS.txt`. Check the file and the signing certificate before installing:

```text
sha256sum -c SHA256SUMS.txt
apksigner verify --print-certs ForYouRecorder-<version>-arm64-v8a.apk
```

The release signing certificate has this SHA-256 fingerprint. If yours differs, do not install the APK.

```text
80:8F:4D:C6:59:86:EE:DC:19:14:71:50:DB:7B:24:33:8B:CF:B8:AA:F8:81:F0:01:08:75:01:A9:37:0D:03:46
```

## Features

- **Pick your sound.** Internal sound (Android 10 or newer), microphone, or silent. The choice is remembered.
- **Three quality presets.** Hemat (720p, 30 fps), Standar (1080p, 30 fps), and Tinggi (1080p, 60 fps), with an approximate size per minute shown for each.
- **Control from the notification.** Pause, resume, and stop without opening the app. Recording runs as a foreground service with a persistent notification.
- **Optional 3 second countdown** before recording starts.
- **English or Indonesian.** Pick the interface language in Settings. It applies at once, including the recording notification.
- **You decide what happens next.** Save to the gallery (`Movies/ForYou Recorder`), share through the system share sheet, or delete with confirmation. Nothing is deleted automatically.
- **Safe on low storage.** Recording will not start with less than 200 MB free, and stops by itself, keeping the file intact, if space drops below 200 MB.
- **Damaged recordings are marked** and cannot be played, shared, or saved, so a broken file never reaches your gallery.

## Privacy

ForYou Recorder is built so you can check the claims yourself.

- The app does **not** request the `INTERNET` permission. It cannot send data anywhere.
- No ads, no analytics, no crash reporting, no account.
- Cloud backup is switched off, so recordings are not copied to your Google account.
- Unsaved recordings stay in the app's private storage until you save, share, or delete them.
- The microphone is used only when you choose "Mikrofon". Screen capture permission is requested for every session.

You can confirm the permissions of any APK with the Android SDK tool:

```text
aapt dump permissions ForYouRecorder-<version>-arm64-v8a.apk
```

## Known limitations

- The video keeps the orientation the recording started in. Rotating the phone mid recording does not resize the video.
- If Android kills the app during recording, the unfinished file cannot be played and is shown as damaged.
- Some apps (for example streaming services with DRM) block screen and audio capture. This is an Android restriction.
- Internal sound needs Android 10 or newer. On Android 8 and 9 use the microphone or record without sound.

## Build from source

Requirements: Flutter 3.44 or newer, JDK 17 or newer, and the Android SDK with platform 36. Test on a physical device, because internal audio and screen capture permission are unreliable on emulators.

```text
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

Release builds must be split per architecture. A universal APK is about 45 MB, while the arm64 build is about 17 MB.

Without a signing key, the release build falls back to the debug key so contributors can still run it. Official releases are signed with a private key kept outside this repository.

## Project documents

| Document | Purpose |
| - | - |
| [docs/prd.md](docs/prd.md) | Product requirements (Indonesian): screens, states, features F01 to F07, rules TB-01 to TB-12 |
| [DESIGN.md](DESIGN.md) | Design tokens and interface patterns |
| [docs/keputusan-teknis.md](docs/keputusan-teknis.md) | Why each technical choice was made |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to report issues and send changes |
| [SECURITY.md](SECURITY.md) | How to report a vulnerability |
| [CHANGELOG.md](CHANGELOG.md) | Release history |

## How it works

The recording engine is native Kotlin, not a plugin: `MediaProjection` captures the screen, `MediaCodec` encodes H.264 video and AAC audio, and `MediaMuxer` writes the MP4. A thin layer of platform channels connects it to the Flutter interface. See [docs/keputusan-teknis.md](docs/keputusan-teknis.md) for the reasoning.

## Sponsor this project

ForYou Recorder is free, with no ads and no tracking. If it is useful to you, you can support its development on [Saweria](https://saweria.co/niceguypan). Sponsoring is optional, and the app works the same without it.

## License

[MIT](LICENSE) © 2026 M. Rezky Revansyah Suprihono
