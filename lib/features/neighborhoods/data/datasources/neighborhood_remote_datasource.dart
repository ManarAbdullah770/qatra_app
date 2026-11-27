import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/neighborhood_model.dart';

class NeighborhoodRemoteDataSource {
  final Dio _dio;

  NeighborhoodRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<List<NeighborhoodModel>> getNeighborhoods() async {
    final response = await _dio.get(ApiEndpoints.neighborhoods);
    final data = response.data;
    if (data is List) {
      return data
          .map((e) => NeighborhoodModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
