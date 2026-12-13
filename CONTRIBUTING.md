# Contributing to ForYou Recorder

Thanks for your interest. Bug reports, ideas, and pull requests are welcome. Please read this page first so your time is well spent.

Ringkasan dalam bahasa Indonesia ada di bagian bawah halaman ini.

## Before you start

ForYou Recorder is deliberately small. The product is defined in [docs/prd.md](docs/prd.md), and anything listed under **Di Luar Cakupan V1** (out of scope) will not be accepted, even if well built. That list includes a video editor, front camera overlay, on screen drawing, live streaming, accounts or cloud sync, a floating button, ads or analytics, mixing internal sound with microphone, renaming files, interface languages other than Indonesian, and free form quality settings.

If you are unsure whether an idea fits, open an issue first and describe it.

## Reporting a bug

Use the **Bug report** template. The most useful reports include the phone model, Android version, the APK you installed, the audio source and quality preset, and exact steps. For recording problems, say how long the recording was. Do not attach recordings that contain private content.

To report a security problem, do not open a public issue. See [SECURITY.md](SECURITY.md).

## Sending a change

1. Fork the repository and create a branch from `main`.
2. Make a focused change. One pull request should do one thing.
3. Run the checks locally. All of them must pass:

   ```text
   flutter pub get
   flutter analyze
   flutter test
   ```

4. If you touch recording, audio, permissions, or saving, test on a **physical Android device**. Internal audio and screen capture permission cannot be tested reliably on an emulator. State the device and Android version in the pull request.
5. Open the pull request and fill in the checklist.

## Rules the project enforces

These come from the [PRD](docs/prd.md). Pull requests that break them will be asked to change.

- **Privacy first (TB-01, TB-02).** No `INTERNET` permission, no ads, no analytics, no libraries that collect data. After adding a dependency, check the merged manifest:

  ```text
  aapt dump permissions build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
  ```

- **APK size.** The release APK stays under 25 MB. Prefer a few lines of code or a platform feature over a new dependency, and explain any new dependency in [docs/keputusan-teknis.md](docs/keputusan-teknis.md).
- **Recording state flow.** Follow the states and transitions in section 5 of the PRD (TB-11). Do not invent new ones.
- **Interface text.** Use the exact messages in the PRD: formal Indonesian, short, no exclamation marks. Every empty or error state must offer a way back (TB-12). Texts live in `lib/l10n/app_id.arb` and `lib/l10n/app_en.arb`, never in widgets. Add every new text to both files, then run `flutter gen-l10n`.
- **Code size and shape.** Source files stay under 500 lines. Give each module one responsibility and point dependencies at abstractions where a boundary needs it.
- **No raw design values in screens.** Colors, spacing, radii, and type styles come from the theme files.
- **Writing.** Avoid two consecutive hyphens in prose, comments, commit messages, and interface text. Code syntax and CLI options are exempt.
- **Tests.** New behavior comes with a test. Error paths count.

## Commit messages

Write a message that explains what changed and why. A short summary line, then details if needed. Do not add AI tool attribution or `Co-authored-by` trailers for tools.

## Bahasa Indonesia (ringkas)

- Baca [docs/prd.md](docs/prd.md) dulu. Fitur di bagian "Di Luar Cakupan V1" tidak diterima.
- Sebelum mengirim PR, jalankan `flutter analyze` dan `flutter test`. Untuk perubahan pada perekaman, suara, izin, atau penyimpanan, uji di perangkat Android fisik dan sebutkan perangkatnya.
- Jangan menambah izin internet, iklan, atau analitik. Jaga APK rilis di bawah 25 MB.
- Pesan antarmuka mengikuti PRD: bahasa Indonesia formal, singkat, tanpa tanda seru. Teks ada di `lib/l10n/app_id.arb` dan `app_en.arb`. Tambahkan ke keduanya, lalu jalankan `flutter gen-l10n`.
- Satu file kode maksimal 500 baris. Hindari dua tanda hubung berurutan dalam teks.
- Laporan celah keamanan jangan lewat issue publik. Lihat [SECURITY.md](SECURITY.md).
