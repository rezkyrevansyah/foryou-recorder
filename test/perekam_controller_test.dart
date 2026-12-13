import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/models/preset_kualitas.dart';
import 'package:foryou_recorder/recorder/pengaturan_controller.dart';
import 'package:foryou_recorder/recorder/perekam_controller.dart';
import 'package:foryou_recorder/recorder/perekam_platform.dart';

import 'fake_platform.dart';
import 'fake_store.dart';

/// Controller tanpa jeda hitung mundur supaya tes tidak menunggu detik sungguhan.
Future<(PerekamController, FakePlatform)> _siapkan({
  FakePlatform? platform,
  FakeStore? store,
}) async {
  final p = platform ?? FakePlatform();
  final c = PerekamController(
    p,
    PengaturanController(store ?? FakeStore()),
    jedaHitung: Duration.zero,
  );
  await c.mulaiMemantau();
  addTearDown(c.dispose);
  return (c, p);
}

Future<void> _tunggu() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Map<String, Object?> _selesai() => {
  'tipe': 'selesai',
  'id': 'Rekaman_20261213_143005',
  'alasan': 'pengguna',
  'durasiMs': 5000,
  'ukuranBytes': 10,
  'sumber': 'tanpaSuara',
};

void main() {
  test(
    'saluran native melempar galat saat siapkan: kembali ke siap dengan pesan',
    () async {
      final (c, _) = await _siapkan(
        platform: FakePlatform()..lemparSiapkan = true,
      );

      await c.mulai();

      expect(c.fase, FasePerekam.siap);
      expect(c.pesan, PesanPerekam.gagalMulai);
    },
  );

  test(
    'mulai gagal di native: pesan gagal mulai, aplikasi tidak ke latar belakang',
    () async {
      final (c, p) = await _siapkan(
        platform: FakePlatform()..mulaiBerhasil = false,
      );

      await c.mulai();

      expect(c.fase, FasePerekam.siap);
      expect(c.pesan, PesanPerekam.gagalMulai);
      expect(p.panggilan, isNot(contains('latarBelakang')));
    },
  );

  test('ketukan ganda Mulai Rekam hanya memulai satu sesi', () async {
    final (c, p) = await _siapkan();

    await Future.wait([c.mulai(), c.mulai()]);

    expect(p.panggilan.where((x) => x.startsWith('siapkan')), hasLength(1));
    expect(p.panggilan.where((x) => x.startsWith('mulai')), hasLength(1));
  });

  test(
    'ruang penyimpanan kurang memberi pesan PRD dan tidak memulai',
    () async {
      final (c, p) = await _siapkan(
        platform: FakePlatform(
          hasilSiap: const HasilSiap(ok: false, kode: 'ruang_kurang'),
        ),
      );

      await c.mulai();

      expect(c.pesan, PesanPerekam.ruangKurang);
      expect(p.panggilan.where((x) => x.startsWith('mulai')), isEmpty);
    },
  );

  test(
    'perubahan kualitas saat merekam baru berlaku untuk rekaman berikutnya',
    () async {
      final (c, p) = await _siapkan();
      await c.mulai();
      p.kirim({'tipe': 'status', 'status': 'merekam', 'durasiMs': 0});
      await _tunggu();
      expect(c.fase, FasePerekam.merekam);
      expect(c.preset, PresetKualitas.standar);

      await c.pengaturan.ubahPreset(PresetKualitas.tinggi);

      expect(c.preset, PresetKualitas.standar);
      p.kirim(_selesai());
      await _tunggu();
      expect(c.preset, PresetKualitas.tinggi);
    },
  );

  test(
    'Jeda, Lanjut, dan Berhenti: ketukan ganda hanya mengirim satu perintah',
    () async {
      final (c, p) = await _siapkan();
      p.tahanAksi = Completer<void>();

      final a = c.berhenti();
      final b = c.berhenti();
      expect(c.sedangMemproses, isTrue);
      p.tahanAksi!.complete();
      await Future.wait([a, b]);

      expect(p.panggilan.where((x) => x == 'berhenti'), hasLength(1));
      expect(c.sedangMemproses, isFalse);
    },
  );

  test('perintah yang gagal dikirim membuka kembali tombol', () async {
    final (c, _) = await _siapkan(platform: FakePlatform()..lemparAksi = true);

    await c.jeda();

    expect(c.sedangMemproses, isFalse);
  });

  test(
    'acara selesai menghapus pesan sesi lama dan mencatat rekaman terakhir',
    () async {
      final (c, p) = await _siapkan();
      p.kirim({
        'tipe': 'status',
        'status': 'merekam',
        'durasiMs': 0,
        'disesuaikan': true,
      });
      await _tunggu();
      expect(c.pesan, PesanPerekam.kualitasDisesuaikan);

      p.kirim(_selesai());
      await _tunggu();

      expect(c.pesan, isNull);
      expect(c.rekamanTerakhir?.id, 'Rekaman_20261213_143005');
      expect(c.fase, FasePerekam.siap);
    },
  );

  test(
    'acara selesai yang tidak lengkap tidak menahan layar di keadaan merekam',
    () async {
      final (c, p) = await _siapkan();
      p.kirim({'tipe': 'status', 'status': 'merekam', 'durasiMs': 0});
      await _tunggu();
      expect(c.fase, FasePerekam.merekam);

      p.kirim({'tipe': 'selesai'}); // id dan durasi hilang
      await _tunggu();

      expect(c.fase, FasePerekam.siap);
      expect(c.rekamanTerakhir, isNull);
    },
  );

  test('acara terlalu singkat dan galat memberi pesan PRD', () async {
    final (c, p) = await _siapkan();

    p.kirim({'tipe': 'terlalu_singkat'});
    await _tunggu();
    expect(c.pesan, PesanPerekam.terlaluSingkat);

    p.kirim({'tipe': 'galat'});
    await _tunggu();
    expect(c.pesan, PesanPerekam.gagalMulai);
  });

  test(
    'saluran native yang gagal saat memantau tidak menjatuhkan controller',
    () async {
      final c = PerekamController(
        _PlatformRusak(),
        PengaturanController(FakeStore()),
      );
      addTearDown(c.dispose);

      await c.mulaiMemantau();

      expect(c.fase, FasePerekam.siap);
    },
  );
}

class _PlatformRusak extends FakePlatform {
  @override
  Future<int> versiAndroid() async => throw StateError('saluran native gagal');
}
