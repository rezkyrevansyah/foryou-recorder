/// Preset kualitas rekaman (PRD F06). Nama preset dikirim apa adanya ke kode native.
enum PresetKualitas {
  hemat('Hemat', '720p, 30 fps', 30),
  standar('Standar', '1080p, 30 fps', 60),
  tinggi('Tinggi', '1080p, 60 fps', 90);

  const PresetKualitas(this.judul, this.rincian, this.mbPerMenit);

  final String judul;
  final String rincian;

  /// Perkiraan ukuran berkas per menit pada layar 1080 x 2400. Sesuai batas bitrate di sisi native.
  final int mbPerMenit;

  String get ringkas => '$judul · $rincian';

  String get perkiraanUkuran => 'sekitar $mbPerMenit MB/menit';
}
