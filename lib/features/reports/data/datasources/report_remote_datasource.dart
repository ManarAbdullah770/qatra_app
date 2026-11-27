import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/report_model.dart';

class ReportRemoteDataSource {
  final Dio _dio;

  ReportRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ReportResponseModel> submitReport(SubmitReportRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.reports,
      data: request.toJson(),
    );
    return ReportResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> submitFollowup(int reportId, FollowupRequest request) async {
    await _dio.post(
      ApiEndpoints.reportFollowup(reportId),
      data: request.toJson(),
    );
  }
}
