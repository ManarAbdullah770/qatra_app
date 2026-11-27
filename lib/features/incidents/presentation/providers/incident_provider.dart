import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/incident_remote_datasource.dart';
import '../../data/models/incident_model.dart';
import '../../data/repositories/incident_repository_impl.dart';

final incidentRepositoryProvider = Provider<IncidentRepositoryImpl>(
  (ref) => IncidentRepositoryImpl(dataSource: IncidentRemoteDataSource()),
);

final incidentsProvider =
    FutureProvider.autoDispose<List<IncidentModel>>((ref) async {
  final repo = ref.read(incidentRepositoryProvider);
  return repo.getIncidents();
});

// Fetches incidents and returns the one matching neighborhoodId
final neighborhoodIncidentProvider =
    FutureProvider.autoDispose.family<IncidentModel?, int>((ref, neighborhoodId) async {
  final repo = ref.read(incidentRepositoryProvider);
  final incidents = await repo.getIncidents();
  try {
    return incidents.firstWhere((i) => i.neighborhoodId == neighborhoodId);
  } catch (_) {
    return null;
  }
});
