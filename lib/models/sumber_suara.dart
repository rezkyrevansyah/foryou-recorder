/// Sumber suara rekaman (PRD F02). Teks persis mengikuti desain dan PRD.
enum SumberSuara {
  suaraInternal(
    'Suara internal',
    'Sebagian aplikasi memblokir perekaman suara internal.',
  ),
  mikrofon('Mikrofon', 'Suara dari sekitar perangkat.'),
  tanpaSuara('Tanpa suara', 'Rekam layar tanpa audio.');

  const SumberSuara(this.judul, this.keterangan);

  final String judul;
  final String keterangan;
}
