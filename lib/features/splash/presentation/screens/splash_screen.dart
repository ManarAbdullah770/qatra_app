import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../neighborhoods/presentation/providers/neighborhood_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _ring1;
  late Animation<double> _ring2;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _ring1 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
    _ring2 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _initialize();
  }

  Future<void> _initialize() async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final repo = ref.read(neighborhoodRepositoryProvider);
      final neighborhoods = await repo.getNeighborhoods();
      ref
          .read(selectedNeighborhoodProvider.notifier)
          .setFromStorage(neighborhoods);
    } catch (_) {
      // Silently handle - will show empty state in neighborhood screen
    }
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            // Ripple circles + icon
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer ring
                      Opacity(
                        opacity: (1 - _ring1.value).clamp(0.0, 0.3),
                        child: Container(
                          width: 220 * _ring1.value,
                          height: 220 * _ring1.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withAlpha(50),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      // Middle ring
                      Opacity(
                        opacity: (1 - _ring2.value).clamp(0.0, 0.4),
                        child: Container(
                          width: 160 * _ring2.value,
                          height: 160 * _ring2.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withAlpha(70),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      // Static inner circle
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(20),
                        ),
                      ),
                      // Drop icon
                      const _WaterDropIcon(size: 72),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            const Text(
              'قطرة',
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.w700,
                fontFamily: 'Cairo',
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'إدارة الاحتياج المائي المحلي',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                fontFamily: 'Cairo',
              ),
            ),
            const Spacer(flex: 2),
            // Loading dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Dot(delay: 0, controller: _pulseController),
                const SizedBox(width: 8),
                _Dot(delay: 0.3, controller: _pulseController),
                const SizedBox(width: 8),
                _Dot(delay: 0.6, controller: _pulseController),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'جارِ التحميل',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _WaterDropIcon extends StatelessWidget {
  final double size;
  const _WaterDropIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DropPainter()),
    );
  }
}

class _DropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Draw water drop shape
    final path = Path();
    path.moveTo(w / 2, 0);
    path.cubicTo(w * 0.9, h * 0.4, w, h * 0.6, w / 2, h);
    path.cubicTo(0, h * 0.6, w * 0.1, h * 0.4, w / 2, 0);
    path.close();
    canvas.drawPath(path, paint);

    // Inner circle (eye of drop)
    final innerPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(w / 2, h * 0.58),
      w * 0.18,
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(_DropPainter oldDelegate) => false;
}

class _Dot extends StatelessWidget {
  final double delay;
  final AnimationController controller;

  const _Dot({required this.delay, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final val = ((controller.value - delay) % 1.0).clamp(0.0, 1.0);
        final opacity = val < 0.5 ? val * 2 : (1 - val) * 2;
        return Opacity(
          opacity: opacity.clamp(0.3, 1.0),
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
