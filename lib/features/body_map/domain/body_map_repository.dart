import 'body_map_models.dart';

abstract interface class BodyMapRepository {
  Future<List<BodyMapEntry>> getEntries(BodyMapViewMode mode);
}
