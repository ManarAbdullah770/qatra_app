import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../neighborhoods/data/models/neighborhood_model.dart';
import '../../../neighborhoods/presentation/providers/neighborhood_provider.dart';
import '../../../reports/presentation/providers/report_provider.dart';
import '../../../incidents/presentation/providers/incident_provider.dart';
import 'confirmation_screen.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  String _selectedQuickButton = 'outage';
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final neighborhood = ref.read(selectedNeighborhoodProvider);
    if (neighborhood == null) {
      _showError('الرجاء اختيار حيّك أولاً');
      return;
    }

    final result = await ref.read(reportSubmissionProvider.notifier).submitReport(
          neighborhoodId: neighborhood.id,
          text: _textController.text.trim(),
          quickButton: _selectedQuickButton,
        );

    if (!mounted) return;

    if (result != null) {
      int relatedReports = 0;
      try {
        final repo = ref.read(incidentRepositoryProvider);
        final incidents = await repo.getIncidents();
        final match =
            incidents.where((i) => i.neighborhoodId == neighborhood.id).toList();
        if (match.isNotEmpty) {
          relatedReports = match.first.reportsCount;
        }
      } catch (_) {}

      if (!mounted) return;
      _textController.clear();
      setState(() => _selectedQuickButton = 'outage');
      ref.read(reportSubmissionProvider.notifier).reset();

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(
            reportId: result.id,
            needsFollowup: result.needsFollowup,
            relatedReports: relatedReports,
          ),
        ),
      );
    } else {
      final state = ref.read(reportSubmissionProvider);
      if (state.errorMessage != null) {
        _showError(state.errorMessage!);
      }
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'تنبيه',
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
          ),
          content: Text(
            message,
            style: GoogleFonts.cairo(fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'حسناً',
                style: GoogleFonts.cairo(
                    color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final neighborhood = ref.watch(selectedNeighborhoodProvider);
    final neighborhoodsAsync = ref.watch(neighborhoodsProvider);
    final submissionState = ref.watch(reportSubmissionProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        // الشل يتولى الـ safe area السفلية — نمنع التكرار
        bottom: false,
        child: Column(
          children: [
            // Top bar — RTL: start = right side
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const _QatraLogo(),
                  const SizedBox(width: 8),
                  Text(
                    'قطرة',
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              // ✅ الـ ScrollView يتولى التعامل مع الكيبورد بنفسه عبر bottomInset
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  // ✅ نضيف مساحة كافية أسفل المحتوى عند ظهور الكيبورد
                  bottomInset > 0 ? bottomInset + 24 : 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Neighborhood dropdown card
                    _NeighborhoodDropdownCard(
                      neighborhoodsAsync: neighborhoodsAsync,
                      selected: neighborhood,
                      onChanged: (n) {
                        if (n != null) {
                          ref
                              .read(selectedNeighborhoodProvider.notifier)
                              .selectNeighborhood(n);
                        }
                      },
                    ),
                    const SizedBox(height: 28),

                    // Question header
                    Text(
                      'ما المشكلة؟',
                      style: GoogleFonts.cairo(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اختر ما يناسب حالتك',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Radio cards
                    _RadioCard(
                      label: 'انقطاع الماء',
                      value: 'outage',
                      groupValue: _selectedQuickButton,
                      onChanged: (v) =>
                          setState(() => _selectedQuickButton = v),
                    ),
                    const SizedBox(height: 10),
                    _RadioCard(
                      label: 'مياه ملوثة',
                      value: 'contaminated',
                      groupValue: _selectedQuickButton,
                      onChanged: (v) =>
                          setState(() => _selectedQuickButton = v),
                    ),
                    const SizedBox(height: 24),

                    // Additional details
                    Text(
                      'تفاصيل إضافية (اختياري)',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textController,
                      minLines: 3,
                      maxLines: 5,
                      textDirection: TextDirection.rtl,
                      // ✅ نضمن أن الكيبورد لا يغطي خانة الإدخال
                      scrollPadding: const EdgeInsets.only(bottom: 120),
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'مثال: ما وصلنا ماء من 3 أيام',
                        hintStyle: GoogleFonts.cairo(
                          color: AppColors.textHint,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ✅ زر الإرسال داخل الـ ScrollView — لن يرتفع أبداً مع الكيبورد
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: submissionState.isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: submissionState.isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                'إرسال البلاغ',
                                style: GoogleFonts.cairo(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────

class _QatraLogo extends StatelessWidget {
  const _QatraLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.water_drop, color: Colors.white, size: 18),
    );
  }
}

class _NeighborhoodDropdownCard extends StatelessWidget {
  final AsyncValue<List<NeighborhoodModel>> neighborhoodsAsync;
  final NeighborhoodModel? selected;
  final ValueChanged<NeighborhoodModel?> onChanged;

  const _NeighborhoodDropdownCard({
    required this.neighborhoodsAsync,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: neighborhoodsAsync.when(
              loading: () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'جارٍ تحميل الأحياء...',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              error: (_, __) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'تعذّر تحميل الأحياء',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              data: (neighborhoods) {
                NeighborhoodModel? validSelected;
                if (selected != null) {
                  for (final n in neighborhoods) {
                    if (n.id == selected!.id) {
                      validSelected = n;
                      break;
                    }
                  }
                }

                return DropdownButtonHideUnderline(
                  child: DropdownButton<NeighborhoodModel>(
                    value: validSelected,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary),
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    hint: Text(
                      'اختر حيّك',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onChanged: onChanged,
                    items: neighborhoods
                        .map(
                          (n) => DropdownMenuItem<NeighborhoodModel>(
                            value: n,
                            child: Text(
                              'حيّك: ${n.nameAr}',
                              style: GoogleFonts.cairo(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RadioCard extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  const _RadioCard({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.circle, color: Colors.white, size: 10)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}