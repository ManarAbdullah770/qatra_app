import '../../data/datasources/incident_remote_datasource.dart';
import '../../data/models/incident_model.dart';

abstract class IncidentRepository {
  Future<List<IncidentModel>> getIncidents();
}

class IncidentRepositoryImpl implements IncidentRepository {
  final IncidentRemoteDataSource _dataSource;

  IncidentRepositoryImpl({IncidentRemoteDataSource? dataSource})
      : _dataSource = dataSource ?? IncidentRemoteDataSource();

  @override
  Future<List<IncidentModel>> getIncidents() async {
    return await _dataSource.getIncidents();
  }
}
