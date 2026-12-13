/// Bahasa tampilan aplikasi. Kode mengikuti nama berkas ARB di `lib/l10n`.
enum BahasaAplikasi {
  indonesia('id'),
  inggris('en');

  const BahasaAplikasi(this.kode);

  final String kode;
}
