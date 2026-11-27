import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../neighborhoods/presentation/providers/neighborhood_provider.dart';
import '../../../incidents/data/models/incident_model.dart';
import '../../../incidents/presentation/providers/incident_provider.dart';
import '../../../shell/presentation/screens/main_shell.dart';

// ── ثوابت المراحل والحالات ─────────────────────────────────

const _kStages = [
  _StageMeta(status: 0, label: 'جديدة'),
  _StageMeta(status: 1, label: 'مؤكدة'),
  _StageMeta(status: 2, label: 'قيد المتابعة'),
  _StageMeta(status: 3, label: 'تم الحل'),
];

class _StageMeta {
  final int status;
  final String label;
  const _StageMeta({
    required this.status,
    required this.label,
  });
}

// ── مساعدات التنسيق ومعالجة الأخطاء ───────────────────────

TextStyle _cairo({
  double size = 14,
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.textPrimary,
  double? height,
}) {
  return GoogleFonts.cairo(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}

String _localizeError(Object error) {
  final raw = error.toString().replaceAll('Exception:', '').trim().toLowerCase();

  final hasEnglish = RegExp(r'[a-zA-Z]').hasMatch(raw);
  if (hasEnglish ||
      raw.contains('socket') ||
      raw.contains('network') ||
      raw.contains('connection') ||
      raw.contains('timeout') ||
      raw.contains('host')) {
    return 'تعذّر الاتصال بالخادم، تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';
  }

  return raw.isEmpty
      ? 'تعذّر الاتصال بالخادم، حاول مرة أخرى.'
      : error.toString().replaceAll('Exception:', '').trim();
}

String _formatRelativeTime(DateTime dt, {bool compact = false}) {
  final diff = DateTime.now().difference(dt);

  if (diff.inMinutes < 1) return 'الآن';

  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    if (m == 1) return 'قبل دقيقة';
    if (m == 2) return 'قبل دقيقتين';
    if (compact) return 'قبل $m د';
    return m <= 10 ? 'قبل $m دقائق' : 'قبل $m دقيقة';
  }

  if (diff.inHours < 24) {
    final h = diff.inHours;
    if (h == 1) return 'قبل ساعة';
    if (h == 2) return 'قبل ساعتين';
    if (compact || h > 10) return 'قبل $h ساعات';
    return 'قبل $h ساعات';
  }

  final d = diff.inDays;
  if (d == 1) return 'أمس';
  if (d == 2) return 'قبل يومين';
  if (compact || d <= 10) return 'قبل $d أيام';
  return DateFormat('dd/MM/yyyy', 'ar').format(dt);
}

// ── الشاشة الرئيسية ────────────────────────────────────────

class NeighborhoodStatusScreen extends ConsumerStatefulWidget {
  const NeighborhoodStatusScreen({super.key});

  @override
  ConsumerState<NeighborhoodStatusScreen> createState() =>
      _NeighborhoodStatusScreenState();
}

class _NeighborhoodStatusScreenState
    extends ConsumerState<NeighborhoodStatusScreen> {
  bool _isRetrying = false;

  Future<void> _retry(AutoDisposeFutureProviderFamily<IncidentModel?, int> fam,
      int neighborhoodId) async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    try {
      final provider = fam(neighborhoodId);
      ref.invalidate(provider);
      await ref.read(provider.future);
    } catch (_) {
      // سيظهر الخطأ المحدث تلقائياً عبر AsyncValue.error
    } finally {
      if (mounted) {
        setState(() => _isRetrying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final neighborhood = ref.watch(selectedNeighborhoodProvider);

    void goToReport() => ref.read(mainTabProvider.notifier).state = 0;

    if (neighborhood == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: _StatusFeedbackView(
              icon: Icons.location_off_outlined,
              iconSize: 60,
              title: 'لم يُحدَّد الحي',
              subtitle: 'الرجاء اختيار حيّك من شاشة البلاغ أولاً',
              actionLabel: 'الذهاب لشاشة البلاغ',
              onAction: goToReport,
              compactButton: true,
            ),
          ),
        ),
      );
    }

    final provider = neighborhoodIncidentProvider(neighborhood.id);
    final incidentAsync = ref.watch(provider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(provider);
          await ref.read(provider.future).catchError((_) => null);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: _HeaderSection(
                    neighborhoodName: neighborhood.nameAr,
                    incidentAsync: incidentAsync,
                  ),
                ),
              ),
            ),
            ...incidentAsync.when(
              loading: () => [
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
              error: (e, _) => [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverToBoxAdapter(
                    child: _StatusFeedbackView(
                      icon: Icons.cloud_off_rounded,
                      iconSize: 60,
                      title: 'تعذّر تحميل البيانات',
                      subtitle: _localizeError(e),
                      actionLabel: _isRetrying ? 'جارٍ المحاولة...' : 'إعادة المحاولة',
                      onAction: () =>
                          _retry(neighborhoodIncidentProvider, neighborhood.id),
                      isOutlined: true,
                      withRetryIcon: true,
                      isLoading: _isRetrying,
                    ),
                  ),
                ),
              ],
              data: (incident) => [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverToBoxAdapter(
                    child: incident == null
                        ? _StatusFeedbackView(
                            icon: Icons.water_drop_outlined,
                            title: 'لا توجد بلاغات نشطة',
                            subtitle:
                                'لا توجد بلاغات أو انقطاعات نشطة\nمسجلة في حيّك حالياً.',
                            actionLabel: 'إرسال بلاغ',
                            onAction: goToReport,
                          )
                        : Column(
                            children: [
                              _StatusCard(incident: incident),
                              const SizedBox(height: 16),
                              _StepperCard(currentStatus: incident.status),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── الترويسة ──────────────────────────────────────────────

class _HeaderSection extends StatelessWidget {
  final String neighborhoodName;
  final AsyncValue<IncidentModel?> incidentAsync;

  const _HeaderSection({
    required this.neighborhoodName,
    required this.incidentAsync,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleText = incidentAsync.when(
      loading: () => 'جارِ التحديث...',
      error: (_, __) => null,
      data: (incident) => incident != null
          ? 'آخر تحديث ${_formatRelativeTime(incident.lastUpdatedAt)}'
          : 'لا توجد حوادث نشطة',
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.water_drop_outlined,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'حي $neighborhoodName',
              style: _cairo(size: 22, weight: FontWeight.w800),
            ),
            if (subtitleText != null) ...[
              const SizedBox(height: 5),
              Text(
                subtitleText,
                style: _cairo(size: 12, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ── بطاقة الحالة الحالية ───────────────────────────────────

class _StatusCard extends StatelessWidget {
  final IncidentModel incident;
  const _StatusCard({required this.incident});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الحالة الحالية',
            style: _cairo(
              size: 13,
              weight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: _StageBadge(status: incident.status),
          ),
          const SizedBox(height: 12),
          Text(
            incident.stageDescription,
            style: _cairo(size: 14, height: 1.6),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  value: _formatRelativeTime(
                    incident.lastUpdatedAt,
                    compact: true,
                  ),
                  label: 'آخر تحديث',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  value: incident.reportsCount.toString(),
                  label: 'بلاغات',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StageBadge extends StatelessWidget {
  final int status;
  const _StageBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final stage = _kStages.cast<_StageMeta?>().firstWhere(
          (s) => s?.status == status,
          orElse: () => null,
        );

    final label = stage?.label ?? 'غير محدد';

    final (bg, fg) = switch (status) {
      0 => (const Color(0xFFE3F2FD), const Color(0xFF1565C0)),
      1 => (AppColors.primary.withAlpha(220), Colors.white),
      2 => (const Color(0xFFFFF3E0), const Color(0xFFE65100)),
      3 => (AppColors.successLight, AppColors.success),
      _ => (AppColors.primary.withAlpha(30), AppColors.primary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: _cairo(size: 14, weight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: _cairo(size: 20, weight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: _cairo(size: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── مؤشر المراحل العمودي ───────────────────────────────────

class _StepperCard extends StatelessWidget {
  final int currentStatus;
  const _StepperCard({required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        children: List.generate(_kStages.length, (i) {
          final stage = _kStages[i];
          return _StepRow(
            label: stage.label,
            isCompleted: currentStatus > stage.status,
            isCurrent: currentStatus == stage.status,
            isLast: i == _kStages.length - 1,
          );
        }),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String label;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLast;

  const _StepRow({
    required this.label,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final active = isCompleted || isCurrent;
    final circleColor = active ? AppColors.primary : AppColors.stepperInactive;
    final lineColor = isCompleted ? AppColors.primary : AppColors.stepperInactive;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          child: Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: active
                    ? Icon(
                        isCompleted ? Icons.check_rounded : Icons.circle,
                        color: Colors.white,
                        size: isCompleted ? 14 : 8,
                      )
                    : null,
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 36,
                  color: lineColor,
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24, right: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: _cairo(
                    size: 15,
                    weight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
                if (isCurrent)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'الحالية',
                      style: _cairo(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ── حاوية موحدة للحالات الفارغة والخطأ ─────────────────────

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _StatusFeedbackView extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;
  final bool isOutlined;
  final bool withRetryIcon;
  final bool compactButton;
  final bool isLoading;

  const _StatusFeedbackView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
    this.iconSize = 40,
    this.isOutlined = false,
    this.withRetryIcon = false,
    this.compactButton = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonChild = Text(
      actionLabel,
      style: _cairo(
        weight: isOutlined ? FontWeight.w500 : FontWeight.w700,
        color: isOutlined ? AppColors.primary : Colors.white,
      ),
    );

    final leadingWidget = isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: isOutlined ? AppColors.primary : Colors.white,
            ),
          )
        : (withRetryIcon
            ? const Icon(Icons.refresh_rounded)
            : const SizedBox.shrink());

    final actionButton = isOutlined
        ? OutlinedButton.icon(
            onPressed: isLoading ? null : onAction,
            icon: leadingWidget,
            label: buttonChild,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          )
        : ElevatedButton(
            onPressed: isLoading ? null : onAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: isOutlined || compactButton ? null : 0,
            ),
            child: buttonChild,
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconSize == 40
              ? Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: iconSize),
                )
              : Icon(icon, size: iconSize, color: AppColors.textSecondary),
          const SizedBox(height: 20),
          Text(title, style: _cairo(size: 20, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: _cairo(size: 14, color: AppColors.textSecondary, height: 1.6),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          compactButton
              ? actionButton
              : SizedBox(width: 200, height: 48, child: actionButton),
        ],
      ),
    );
  }
}