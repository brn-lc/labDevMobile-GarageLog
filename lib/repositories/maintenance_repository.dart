import '../models/maintenance_record.dart';

/// Contrato abstrato do repositório de manutenções (Inversão de Dependência).
abstract class MaintenanceRepository {
  /// Retorna todos os registros ordenados do mais recente para o mais antigo.
  Future<List<MaintenanceRecord>> getAll();

  /// Busca um registro específico pelo identificador único.
  Future<MaintenanceRecord?> getById(String id);

  /// Salva um novo registro de manutenção.
  Future<void> save(MaintenanceRecord record);

  /// Atualiza um registro existente.
  Future<void> update(MaintenanceRecord record);

  /// Remove um registro pelo ID.
  Future<void> delete(String id);
}
