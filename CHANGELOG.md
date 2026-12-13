# Changelog

All notable changes are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## [1.2.0] - 2026-12-13

A new look. Every screen is redrawn with a minimal style and no Material components, and the home screen shows readiness as a small status pill.

### Changed

- New design: light and minimal, one green accent, thin lines, flat buttons, rows, switches, bottom bar, dialog, and toast drawn in the app. Inter and Lucide icons are bundled as assets.
- Home: the large "Ready to record" banner is replaced by a one line pill with a blinking green dot. The record button is now a large round button.
- The pill turns yellow and the record button is disabled when free space is below 200 MB, instead of failing only after a tap.
- The APK is smaller (arm64 about 16.6 MB) because the Material icon font is no longer bundled.
- Blinking and loading animations stop when the system animation setting is off.

## [1.1.0] - 2026-12-13

English joins Indonesian as a display language, and deleting a recording no longer crashes the app.

### Added

- English interface. Settings has a new Language choice: Bahasa Indonesia (default) or English. The choice is saved and applies at once to every screen, to dates and file sizes, and to the notification of the next recording.

### Fixed

- The app crashed when a recording was deleted. The file was removed, but the app closed right after confirming.

### Changed

- Texts now live in ARB files under `lib/l10n` instead of being written in the screens.
- README screenshots are provided in English and Indonesian, and the README has a Sponsor section.

## [1.0.0] - 2026-12-13

First public release. Every V1 feature (F01 to F07 in [docs/prd.md](docs/prd.md)) is implemented and verified on a physical Android device.

### Added

- Screen recording with a native engine (MediaProjection, MediaCodec, MediaMuxer), running as a foreground service of type `mediaProjection`.
- Audio source choice: internal sound (Android 10 or newer), microphone, or no audio.
- Quality presets Hemat (720p, 30 fps), Standar (1080p, 30 fps), and Tinggi (1080p, 60 fps).
- Pause, resume, and stop from the notification.
- Preview with save to gallery (`Movies/ForYou Recorder`), share, and delete with confirmation.
- Recording list with a badge for unsaved recordings, and a damaged state that blocks play, share, and save.
- Settings (quality, countdown, last audio source) and an About screen with privacy statement and usage notes.
- Automatic stop, with the file kept intact, when free space drops below 200 MB.
- Adaptive launcher icon with a themed monochrome variant.

### Security and privacy

- No `INTERNET` permission, no ads, no analytics.
- Cloud backup and device transfer disabled.
- The notification stop action accepts only a per process token.
- Releases are signed with a dedicated key. Certificate fingerprint is listed in the README.

### Known limitations

- Interface language is Indonesian only.
- Video keeps the orientation at the start of the recording.
- A process killed during recording leaves an unplayable file, shown as damaged.

[1.2.0]: https://github.com/rezkyrevansyah/foryou-recorder/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/rezkyrevansyah/foryou-recorder/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/rezkyrevansyah/foryou-recorder/releases/tag/v1.0.0
