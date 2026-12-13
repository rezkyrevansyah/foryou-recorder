import 'bahasa_aplikasi.dart';
import 'preset_kualitas.dart';
import 'sumber_suara.dart';

/// Pilihan Pengguna yang diingat antar sesi (PRD Bagian 9).
class Pengaturan {
  const Pengaturan({
    this.preset = PresetKualitas.standar,
    this.hitungMundur = true,
    this.sumber = SumberSuara.suaraInternal,
    this.bahasa = BahasaAplikasi.indonesia,
  });

  final PresetKualitas preset;
  final bool hitungMundur;
  final SumberSuara sumber;
  final BahasaAplikasi bahasa;

  Pengaturan salin({
    PresetKualitas? preset,
    bool? hitungMundur,
    SumberSuara? sumber,
    BahasaAplikasi? bahasa,
  }) => Pengaturan(
    preset: preset ?? this.preset,
    hitungMundur: hitungMundur ?? this.hitungMundur,
    sumber: sumber ?? this.sumber,
    bahasa: bahasa ?? this.bahasa,
  );

  @override
  bool operator ==(Object other) =>
      other is Pengaturan &&
      other.preset == preset &&
      other.hitungMundur == hitungMundur &&
      other.sumber == sumber &&
      other.bahasa == bahasa;

  @override
  int get hashCode => Object.hash(preset, hitungMundur, sumber, bahasa);
}
