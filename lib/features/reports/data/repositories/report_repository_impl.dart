import '../../data/datasources/report_remote_datasource.dart';
import '../../data/models/report_model.dart';

abstract class ReportRepository {
  Future<ReportResponseModel> submitReport(SubmitReportRequest request);
  Future<void> submitFollowup(int reportId, FollowupRequest request);
}

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource _dataSource;

  ReportRepositoryImpl({ReportRemoteDataSource? dataSource})
      : _dataSource = dataSource ?? ReportRemoteDataSource();

  @override
  Future<ReportResponseModel> submitReport(SubmitReportRequest request) async {
    return await _dataSource.submitReport(request);
  }

  @override
  Future<void> submitFollowup(int reportId, FollowupRequest request) async {
    await _dataSource.submitFollowup(reportId, request);
  }
}
