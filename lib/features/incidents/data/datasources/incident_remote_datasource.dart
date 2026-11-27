import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/incident_model.dart';

class IncidentRemoteDataSource {
  final Dio _dio;

  IncidentRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<List<IncidentModel>> getIncidents() async {
    final response = await _dio.get(ApiEndpoints.incidents);
    final data = response.data;
    if (data is List) {
      return data
          .map((e) => IncidentModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
