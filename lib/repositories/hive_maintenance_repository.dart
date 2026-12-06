import 'package:hive/hive.dart';
import '../models/maintenance_record.dart';
import 'maintenance_repository.dart';

/// Implementação offline do repositório de manutenções utilizando Hive (NoSQL).
///
/// Decisão técnica:
/// Armazena mapas serializados (`Box<Map>`) dispensando geradores de código
/// (`build_runner`) e mantendo compatibilidade total com Android, iOS e Web.
class HiveMaintenanceRepository implements MaintenanceRepository {
  final Box<Map> _box;

  HiveMaintenanceRepository(this._box);

  @override
  Future<List<MaintenanceRecord>> getAll() async {
    final records = _box.values
        .map(
          (raw) => MaintenanceRecord.fromMap(
            Map<String, dynamic>.from(raw),
          ),
        )
        .toList();

    // Ordenação cronológica: da mais recente para a mais antiga.
    // Em caso de mesma data, o registro criado mais recentemente aparece primeiro.
    records.sort((a, b) {
      final dateComparison = b.data.compareTo(a.data);
      if (dateComparison != 0) return dateComparison;
      return b.id.compareTo(a.id);
    });

    return List.unmodifiable(records);
  }

  @override
  Future<MaintenanceRecord?> getById(String id) async {
    final raw = _box.get(id);
    if (raw == null) return null;
    return MaintenanceRecord.fromMap(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> save(MaintenanceRecord record) async {
    await _box.put(record.id, record.toMap());
  }

  @override
  Future<void> update(MaintenanceRecord record) async {
    await _box.put(record.id, record.toMap());
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
