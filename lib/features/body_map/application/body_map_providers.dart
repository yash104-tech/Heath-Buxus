import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_body_map_repository.dart';
import '../domain/body_map_models.dart';
import '../domain/body_map_repository.dart';

final bodyMapRepositoryProvider = Provider<BodyMapRepository>((ref) {
  return MockBodyMapRepository();
});

final bodyMapViewModeProvider = StateProvider<BodyMapViewMode>((ref) {
  return BodyMapViewMode.medicalHistory;
});

final bodyMapEntriesProvider = FutureProvider<List<BodyMapEntry>>((ref) {
  final mode = ref.watch(bodyMapViewModeProvider);
  return ref.watch(bodyMapRepositoryProvider).getEntries(mode);
});
