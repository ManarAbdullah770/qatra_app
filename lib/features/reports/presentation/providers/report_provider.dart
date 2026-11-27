// Reports provider
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/report_remote_datasource.dart';
import '../../data/models/report_model.dart';
import '../../data/repositories/report_repository_impl.dart';
import '../../../../core/storage/local_storage_service.dart';

final reportRepositoryProvider = Provider<ReportRepositoryImpl>(
  (ref) => ReportRepositoryImpl(dataSource: ReportRemoteDataSource()),
);

// State for report submission
class ReportSubmissionState {
  final bool isLoading;
  final String? errorMessage;
  final ReportResponseModel? response;

  const ReportSubmissionState({
    this.isLoading = false,
    this.errorMessage,
    this.response,
  });

  ReportSubmissionState copyWith({
    bool? isLoading,
    String? errorMessage,
    ReportResponseModel? response,
    bool clearError = false,
    bool clearResponse = false,
  }) {
    return ReportSubmissionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      response: clearResponse ? null : (response ?? this.response),
    );
  }
}

class ReportSubmissionNotifier extends Notifier<ReportSubmissionState> {
  @override
  ReportSubmissionState build() => const ReportSubmissionState();

  Future<ReportResponseModel?> submitReport({
    required int neighborhoodId,
    required String text,
    required String quickButton,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearResponse: true);
    try {
      final repo = ref.read(reportRepositoryProvider);
      final request = SubmitReportRequest(
        deviceKey: LocalStorageService.deviceKey,
        neighborhoodId: neighborhoodId,
        text: text,
        quickButton: quickButton,
      );
      final response = await repo.submitReport(request);
      state = state.copyWith(isLoading: false, response: response);
      return response;
    } on Exception catch (e) {
      final msg = _extractMessage(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return null;
    }
  }

  Future<bool> submitFollowup({
    required int reportId,
    required int durationDays,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(reportRepositoryProvider);
      final request = FollowupRequest(
        deviceKey: LocalStorageService.deviceKey,
        durationDays: durationDays,
      );
      await repo.submitFollowup(reportId, request);
      state = state.copyWith(isLoading: false);
      return true;
    } on Exception catch (e) {
      final msg = _extractMessage(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return false;
    }
  }

  void reset() {
    state = const ReportSubmissionState();
  }

  String _extractMessage(Exception e) {
    final str = e.toString();
    if (str.contains('QatraApiException')) {
      return str.replaceAll('Exception: ', '').replaceAll('QatraApiException: ', '');
    }
    // Try to get from DioException message
    if (str.contains('message:')) {
      final match = RegExp(r'message: (.+)').firstMatch(str);
      if (match != null) return match.group(1) ?? str;
    }
    return str.replaceAll('Exception: ', '');
  }
}

final reportSubmissionProvider =
    NotifierProvider<ReportSubmissionNotifier, ReportSubmissionState>(
  ReportSubmissionNotifier.new,
);
