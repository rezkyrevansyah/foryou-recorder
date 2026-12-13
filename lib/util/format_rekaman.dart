/// Format tampilan sesuai PRD Bagian 7: tanggal-jam WIB, durasi mm:ss atau jj:mm:ss, dan ukuran berkas.
abstract final class FormatRekaman {
  static const _bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String _dua(int n) => n.toString().padLeft(2, '0');

  /// Contoh: `13 Des 2026, 14.30 WIB`. Waktu dianggap sudah dalam WIB.
  static String tanggalJam(DateTime t) =>
      '${t.day} ${_bulan[t.month - 1]} ${t.year}, ${_dua(t.hour)}.${_dua(t.minute)} WIB';

  /// Contoh: `01:25` atau `1:02:03`. Durasi tidak diketahui tampil sebagai teks "Tidak diketahui".
  static String durasi(Duration? d) {
    if (d == null) return 'Tidak diketahui';
    final jam = d.inHours;
    final mm = _dua(d.inMinutes % 60);
    final ss = _dua(d.inSeconds % 60);
    return jam > 0 ? '$jam:$mm:$ss' : '$mm:$ss';
  }

  /// Contoh: `84 MB`, `1,5 MB`, `512 KB`. Satu desimal hanya untuk angka di bawah 10.
  static String ukuran(int bytes) {
    const kb = 1024;
    const mb = kb * 1024;
    const gb = mb * 1024;
    String angka(double nilai, String satuan) {
      final bulat = nilai >= 10 || nilai == nilai.roundToDouble();
      final teks = bulat
          ? nilai.round().toString()
          : nilai.toStringAsFixed(1).replaceAll('.', ',');
      return '$teks $satuan';
    }

    if (bytes >= gb) return angka(bytes / gb, 'GB');
    if (bytes >= mb) return angka(bytes / mb, 'MB');
    return '${(bytes / kb).round()} KB';
  }
}
