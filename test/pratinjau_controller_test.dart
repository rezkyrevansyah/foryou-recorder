import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/recorder/pratinjau_controller.dart';
import 'package:foryou_recorder/recorder/rekaman_repository.dart';

import 'fake_repository.dart';

const _id = 'Rekaman_20261213_143005';

Future<(PratinjauController, FakeRepository)> _buka({
  FakeRepository? repo,
}) async {
  final r = repo ?? FakeRepository([contohRekaman(_id)]);
  final c = PratinjauController(r, _id);
  addTearDown(c.dispose);
  await c.muat();
  return (c, r);
}

void main() {
  test(
    'galat tak terduga saat menyimpan: tombol aktif lagi dan pesan PRD tampil',
    () async {
      final (c, r) = await _buka();
      r.galatTakTerduga = StateError('native gagal');

      final hasil = await c.simpanKeGaleri();

      expect(hasil, isNull);
      expect(c.sibuk, isFalse);
      expect(c.galat, PratinjauController.pesanGagalSimpan);
    },
  );

  test(
    'galat tak terduga saat memuat: keadaan gagal muat, bukan "tidak ditemukan"',
    () async {
      final r = FakeRepository([contohRekaman(_id)])
        ..galatTakTerduga = StateError('x');
      final (c, _) = await _buka(repo: r);

      expect(c.status, StatusPratinjau.gagalMuat);
    },
  );

  test('rekaman hilang: status tidak ditemukan', () async {
    final (c, _) = await _buka(repo: FakeRepository());

    expect(c.status, StatusPratinjau.tidakDitemukan);
  });

  test(
    'simpan gagal karena rekaman ternyata rusak: tampilan berpindah ke Rusak',
    () async {
      final r = FakeRepository([contohRekaman(_id)]);
      final (c, _) = await _buka(repo: r);
      r.gagalSimpan = const GalatRekaman('rusak');
      r.items[0] = contohRekaman(_id, rusak: true);

      final hasil = await c.simpanKeGaleri();

      expect(hasil, isNull);
      expect(c.rusak, isTrue);
      expect(c.sibuk, isFalse);
    },
  );

  test(
    'ketukan ganda Simpan hanya mengirim satu permintaan dan tombol tetap nonaktif sampai ditutup',
    () async {
      final (c, r) = await _buka();
      r.tahanSimpan = Completer<void>();

      final a = c.simpanKeGaleri();
      final b = await c.simpanKeGaleri();
      expect(b, isNull);
      expect(c.sibuk, isTrue);
      r.tahanSimpan!.complete();
      expect(await a, HasilPratinjau.disimpan);

      expect(r.panggilan.where((x) => x.startsWith('simpan')), hasLength(1));
      expect(c.sibuk, isTrue); // layar menutup, tombol tidak boleh aktif lagi
    },
  );

  test(
    'Bagikan: tombol aktif lagi setelah menu terbuka dan ketukan ganda diabaikan',
    () async {
      final (c, r) = await _buka();

      await Future.wait([c.bagikan(), c.bagikan()]);

      expect(r.panggilan.where((x) => x.startsWith('bagikan')), hasLength(1));
      expect(c.sibuk, isFalse);
    },
  );

  test('Bagikan gagal memberi pesan dan tidak mengubah rekaman', () async {
    final (c, r) = await _buka();
    r.gagalBagikan = const GalatRekaman('gagal');

    await c.bagikan();

    expect(c.galat, PratinjauController.pesanGagalBagikan);
    expect(c.status, StatusPratinjau.siap);
  });

  test('Hapus gagal: pesan tampil dan rekaman tetap ada', () async {
    final (c, r) = await _buka();
    r.gagalHapus = const GalatRekaman('gagal');

    final hasil = await c.hapus();

    expect(hasil, isNull);
    expect(c.galat, PratinjauController.pesanGagalHapus);
    expect(r.items, hasLength(1));
  });

  test(
    'pemutar gagal membuka berkas: diperlakukan Rusak sehingga Simpan dan Bagikan hilang (TB-08)',
    () async {
      final (c, _) = await _buka();
      expect(c.rusak, isFalse);

      c.pemutarTidakBisa();

      expect(c.rusak, isTrue);
    },
  );
}
