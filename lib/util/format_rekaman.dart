/// Format tampilan sesuai PRD Bagian 7: tanggal-jam WIB, durasi mm:ss atau jj:mm:ss, dan ukuran berkas.
/// Parameter [bahasa] adalah kode bahasa aplikasi (`id` atau `en`). Bawaannya Indonesia.
abstract final class FormatRekaman {
  static const _bulanId = [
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

  static const _bulanEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _dua(int n) => n.toString().padLeft(2, '0');

  /// Contoh: `13 Des 2026, 14.30 WIB` (Indonesia) dan `13 Dec 2026, 14:30 WIB` (English).
  /// Waktu dianggap sudah dalam WIB.
  static String tanggalJam(DateTime t, {String bahasa = 'id'}) {
    final inggris = bahasa == 'en';
    final bulan = (inggris ? _bulanEn : _bulanId)[t.month - 1];
    final pemisah = inggris ? ':' : '.';
    return '${t.day} $bulan ${t.year}, ${_dua(t.hour)}$pemisah${_dua(t.minute)} WIB';
  }

  /// Contoh: `01:25` atau `1:02:03`. Durasi tidak diketahui tampil sebagai [tidakDiketahui].
  static String durasi(
    Duration? d, {
    String tidakDiketahui = 'Tidak diketahui',
  }) {
    if (d == null) return tidakDiketahui;
    final jam = d.inHours;
    final mm = _dua(d.inMinutes % 60);
    final ss = _dua(d.inSeconds % 60);
    return jam > 0 ? '$jam:$mm:$ss' : '$mm:$ss';
  }

  /// Contoh: `84 MB`, `1,5 MB` (Indonesia), `1.5 MB` (English), `512 KB`.
  /// Satu desimal hanya untuk angka di bawah 10.
  static String ukuran(int bytes, {String bahasa = 'id'}) {
    const kb = 1024;
    const mb = kb * 1024;
    const gb = mb * 1024;
    final desimal = bahasa == 'en' ? '.' : ',';
    String angka(double nilai, String satuan) {
      final bulat = nilai >= 10 || nilai == nilai.roundToDouble();
      final teks = bulat
          ? nilai.round().toString()
          : nilai.toStringAsFixed(1).replaceAll('.', desimal);
      return '$teks $satuan';
    }

    if (bytes >= gb) return angka(bytes / gb, 'GB');
    if (bytes >= mb) return angka(bytes / mb, 'MB');
    return '${(bytes / kb).round()} KB';
  }
}
