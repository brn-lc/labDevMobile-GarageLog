import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import '../models/maintenance_record.dart';
import '../models/vehicle.dart';
import '../repositories/maintenance_repository.dart';
import '../repositories/vehicle_repository.dart';

/// Controlador de estado principal gerenciado com Provider + [ChangeNotifier].
///
/// Centraliza as operações CRUD de manutenções, dados do veículo e o cálculo
/// consolidado do total investido.
class DashboardController extends ChangeNotifier {
  final MaintenanceRepository _maintenanceRepository;
  final VehicleRepository _vehicleRepository;

  DashboardController({
    required MaintenanceRepository maintenanceRepository,
    required VehicleRepository vehicleRepository,
  })  : _maintenanceRepository = maintenanceRepository,
        _vehicleRepository = vehicleRepository;

  List<MaintenanceRecord> _records = [];
  Vehicle? _vehicle;
  bool _isLoading = false;
  String? _errorMessage;

  List<MaintenanceRecord> get records => List.unmodifiable(_records);
  Vehicle? get vehicle => _vehicle;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Soma total dos custos de todas as manutenções registradas.
  double get totalInvested {
    return _records.fold(0.0, (sum, record) => sum + record.custo);
  }

  int get totalRecordsCount => _records.length;

  /// Localiza um registro carregado em memória pelo ID (útil para a tela de detalhes).
  MaintenanceRecord? findById(String id) {
    for (final record in _records) {
      if (record.id == id) return record;
    }
    return null;
  }

  /// Carrega veículo e histórico completo de manutenções do Hive.
  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _vehicleRepository.getVehicle(),
        _maintenanceRepository.getAll(),
      ]);
      _vehicle = results[0] as Vehicle?;
      _records = results[1] as List<MaintenanceRecord>;
    } catch (e, stack) {
      _errorMessage = 'Falha ao carregar os dados locais.';
      developer.log('Erro ao carregar dados do Hive', error: e, stackTrace: stack);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Salva ou atualiza o modelo e o ano do veículo.
  Future<void> saveVehicle(Vehicle vehicle) async {
    try {
      await _vehicleRepository.saveVehicle(vehicle);
      _vehicle = vehicle;
      notifyListeners();
    } catch (e, stack) {
      _errorMessage = 'Falha ao salvar os dados do veículo.';
      developer.log('Erro ao salvar veículo', error: e, stackTrace: stack);
      notifyListeners();
      rethrow;
    }
  }

  /// Adiciona uma nova manutenção no Hive e recarrega a lista ordenada.
  Future<void> addRecord(MaintenanceRecord record) async {
    try {
      await _maintenanceRepository.save(record);
      _records = await _maintenanceRepository.getAll();
      notifyListeners();
    } catch (e, stack) {
      _errorMessage = 'Falha ao salvar a manutenção.';
      developer.log('Erro ao salvar registro', error: e, stackTrace: stack);
      notifyListeners();
      rethrow;
    }
  }

  /// Atualiza uma manutenção existente no Hive e recarrega a lista ordenada.
  Future<void> updateRecord(MaintenanceRecord record) async {
    try {
      await _maintenanceRepository.update(record);
      _records = await _maintenanceRepository.getAll();
      notifyListeners();
    } catch (e, stack) {
      _errorMessage = 'Falha ao atualizar a manutenção.';
      developer.log('Erro ao atualizar registro', error: e, stackTrace: stack);
      notifyListeners();
      rethrow;
    }
  }

  /// Remove uma manutenção pelo ID no Hive e atualiza a interface.
  Future<void> removeRecord(String id) async {
    try {
      await _maintenanceRepository.delete(id);
      _records = _records.where((r) => r.id != id).toList();
      notifyListeners();
    } catch (e, stack) {
      _errorMessage = 'Falha ao remover registro.';
      developer.log('Erro ao deletar registro', error: e, stackTrace: stack);
      notifyListeners();
      rethrow;
    }
  }
}
