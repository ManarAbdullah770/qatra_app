import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../neighborhoods/data/models/neighborhood_model.dart';
import '../../../neighborhoods/presentation/providers/neighborhood_provider.dart';

class NeighborhoodSelectorSheet extends ConsumerWidget {
  const NeighborhoodSelectorSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neighborhoodsAsync = ref.watch(neighborhoodsProvider);
    final selected = ref.watch(selectedNeighborhoodProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'اختر حيّك',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          neighborhoodsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.wifi_off_rounded,
                      color: AppColors.textSecondary, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'تعذّر تحميل الأحياء',
                    style: GoogleFonts.cairo(
                        color: AppColors.textSecondary, fontSize: 15),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(neighborhoodsProvider),
                    child: Text('إعادة المحاولة',
                        style: GoogleFonts.cairo(color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            data: (neighborhoods) => ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                shrinkWrap: true,
                itemCount: neighborhoods.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 4),
                itemBuilder: (_, i) {
                  final n = neighborhoods[i];
                  final isSelected = selected?.id == n.id;
                  return _NeighborhoodTile(
                    neighborhood: n,
                    isSelected: isSelected,
                    onTap: () {
                      ref
                          .read(selectedNeighborhoodProvider.notifier)
                          .selectNeighborhood(n);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ),
          SizedBox(
              height: MediaQuery.of(context).viewInsets.bottom + 20),
        ],
      ),
    );
  }
}

class _NeighborhoodTile extends StatelessWidget {
  final NeighborhoodModel neighborhood;
  final bool isSelected;
  final VoidCallback onTap;

  const _NeighborhoodTile({
    required this.neighborhood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withAlpha(15)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_rounded,
              color: isSelected ? AppColors.primary : AppColors.textHint,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                neighborhood.nameAr,
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textPrimary,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
