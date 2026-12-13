import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import 'tekan.dart';

class ItemNav {
  const ItemNav({required this.judul, required this.ikon, this.lencana = 0});

  final String judul;
  final IconData ikon;

  /// Jumlah di lencana kecil. 0 menyembunyikannya.
  final int lencana;
}

/// Navigasi bawah datar: ikon garis, label kecil, dan titik hijau di tab aktif.
class NavBawah extends StatelessWidget {
  const NavBawah({
    super.key,
    required this.item,
    required this.terpilih,
    required this.onPilih,
  });

  final List<ItemNav> item;
  final int terpilih;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.permukaan,
        border: Border(top: BorderSide(color: AppColors.garis)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Row(
        children: [
          for (var i = 0; i < item.length; i++)
            Expanded(
              child: _Tab(
                item: item[i],
                aktif: i == terpilih,
                onTap: () => onPilih(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.aktif, required this.onTap});

  final ItemNav item;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? AppColors.tinta : AppColors.teksKedua;
    final label = item.lencana > 0
        ? '${item.judul}, ${item.lencana}'
        : item.judul;
    return Semantics(
      selected: aktif,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tekan(
        onTap: onTap,
        semanticsAktif: false,
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(item.ikon, size: 22, color: warna),
                  if (item.lencana > 0)
                    Positioned(
                      right: -10,
                      top: -6,
                      child: _Lencana(jumlah: item.lencana),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                item.judul,
                maxLines: 1,
                style: AppText.labelKecil.copyWith(
                  color: warna,
                  fontWeight: aktif ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: aktif ? 4 : 0,
                height: aktif ? 4 : 0,
                decoration: const BoxDecoration(
                  color: AppColors.hijau,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Lencana extends StatelessWidget {
  const _Lencana({required this.jumlah});

  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('lencana'),
      constraints: const BoxConstraints(minWidth: 16),
      height: 16,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.merah,
        borderRadius: AppRadius.circular(AppRadius.penuh),
      ),
      child: Text(
        '$jumlah',
        style: AppText.labelKecil.copyWith(
          color: AppColors.permukaan,
          fontSize: 10,
          height: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
