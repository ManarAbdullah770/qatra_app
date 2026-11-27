import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/neighborhood_remote_datasource.dart';
import '../../data/models/neighborhood_model.dart';
import '../../data/repositories/neighborhood_repository_impl.dart';
import '../../../../core/storage/local_storage_service.dart';

final neighborhoodRepositoryProvider = Provider<NeighborhoodRepositoryImpl>(
  (ref) => NeighborhoodRepositoryImpl(
    dataSource: NeighborhoodRemoteDataSource(),
  ),
);

final neighborhoodsProvider =
    FutureProvider<List<NeighborhoodModel>>((ref) async {
  final repo = ref.read(neighborhoodRepositoryProvider);
  return repo.getNeighborhoods();
});

class SelectedNeighborhoodNotifier
    extends Notifier<NeighborhoodModel?> {
  @override
  NeighborhoodModel? build() => null;

  void selectNeighborhood(NeighborhoodModel neighborhood) {
    state = neighborhood;
    LocalStorageService.saveSelectedNeighborhood(
      id: neighborhood.id,
      name: neighborhood.nameAr,
    );
  }

  void setFromStorage(List<NeighborhoodModel> neighborhoods) {
    final savedId = LocalStorageService.selectedNeighborhoodId;
    if (savedId != null) {
      final found = neighborhoods.where((n) => n.id == savedId).toList();
      if (found.isNotEmpty) {
        state = found.first;
      }
    }
    // لا نختار حياً افتراضياً إذا لم يسبق للمستخدم اختيار حي
  }
}

final selectedNeighborhoodProvider =
    NotifierProvider<SelectedNeighborhoodNotifier, NeighborhoodModel?>(
  SelectedNeighborhoodNotifier.new,
);
