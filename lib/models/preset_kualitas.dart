/// Preset kualitas rekaman (PRD F06). Nama preset dikirim apa adanya ke kode native.
/// Nama tampilannya ada di `lib/l10n`.
enum PresetKualitas {
  hemat('720p, 30 fps', 30),
  standar('1080p, 30 fps', 60),
  tinggi('1080p, 60 fps', 90);

  const PresetKualitas(this.rincian, this.mbPerMenit);

  /// Resolusi dan laju gambar. Sama di semua bahasa.
  final String rincian;

  /// Perkiraan ukuran berkas per menit pada layar 1080 x 2400. Sesuai batas bitrate di sisi native.
  final int mbPerMenit;
}
