import 'preset_kualitas.dart';
import 'sumber_suara.dart';

/// Pilihan Pengguna yang diingat antar sesi (PRD Bagian 9).
class Pengaturan {
  const Pengaturan({
    this.preset = PresetKualitas.standar,
    this.hitungMundur = true,
    this.sumber = SumberSuara.suaraInternal,
  });

  final PresetKualitas preset;
  final bool hitungMundur;
  final SumberSuara sumber;

  Pengaturan salin({
    PresetKualitas? preset,
    bool? hitungMundur,
    SumberSuara? sumber,
  }) => Pengaturan(
    preset: preset ?? this.preset,
    hitungMundur: hitungMundur ?? this.hitungMundur,
    sumber: sumber ?? this.sumber,
  );

  @override
  bool operator ==(Object other) =>
      other is Pengaturan &&
      other.preset == preset &&
      other.hitungMundur == hitungMundur &&
      other.sumber == sumber;

  @override
  int get hashCode => Object.hash(preset, hitungMundur, sumber);
}
