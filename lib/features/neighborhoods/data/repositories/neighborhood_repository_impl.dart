import '../../data/datasources/neighborhood_remote_datasource.dart';
import '../../data/models/neighborhood_model.dart';

abstract class NeighborhoodRepository {
  Future<List<NeighborhoodModel>> getNeighborhoods();
}

class NeighborhoodRepositoryImpl implements NeighborhoodRepository {
  final NeighborhoodRemoteDataSource _dataSource;

  NeighborhoodRepositoryImpl({NeighborhoodRemoteDataSource? dataSource})
      : _dataSource = dataSource ?? NeighborhoodRemoteDataSource();

  @override
  Future<List<NeighborhoodModel>> getNeighborhoods() async {
    return await _dataSource.getNeighborhoods();
  }
}
