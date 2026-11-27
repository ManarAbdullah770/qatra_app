import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

final _currentTabProvider = StateProvider<int>((ref) => 0);

// Global accessor to switch tabs from child widgets
final mainTabProvider = _currentTabProvider;

class MainShell extends ConsumerWidget {
  final List<Widget> pages;
  const MainShell({super.key, required this.pages});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(_currentTabProvider);
    final mq = MediaQuery.of(context);
    // ارتفاع الشريط = 64 + مسافة الـ safe area السفلية (notch/home indicator)
    final bottomSafe = mq.padding.bottom;
    final navBarHeight = 64.0 + bottomSafe;

    void selectTab(int index) =>
        ref.read(_currentTabProvider.notifier).state = index;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // ── الصفحات ─────────────────────────────────────────
          // تأخذ المساحة الكاملة ماعدا ارتفاع الشريط السفلي
          // نُصفّر padding.bottom حتى لا تضيف SafeArea داخلية مسافة مكررة
          Positioned.fill(
            bottom: navBarHeight,
            child: MediaQuery(
              data: mq.copyWith(
                padding: mq.padding.copyWith(bottom: 0),
              ),
              child: IndexedStack(
                index: currentIndex,
                children: pages,
              ),
            ),
          ),

          // ── شريط التنقل ─────────────────────────────────────
          // مثبّت بشكل مطلق في أسفل الشاشة الفيزيائي
          // مع resizeToAvoidBottomInset: false لن يتحرك أبداً
          // الكيبورد يظهر فوقه دون أن يرفعه
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomSafe),
                child: SizedBox(
                  height: 64,
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      _TabItem(
                        label: 'بلاغ',
                        icon: Icons.add_circle_outline_rounded,
                        isSelected: currentIndex == 0,
                        onTap: () => selectTab(0),
                      ),
                      _TabItem(
                        label: 'حالة حيّي',
                        icon: Icons.water_drop_outlined,
                        isSelected: currentIndex == 1,
                        onTap: () => selectTab(1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.cairo(
                color: color,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}