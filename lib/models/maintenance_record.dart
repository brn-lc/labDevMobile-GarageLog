import 'package:flutter/foundation.dart';

/// Modelo de domínio que representa uma manutenção veicular realizada.
///
/// Implementado como classe imutável para garantir previsibilidade no fluxo
/// reativo do Provider e facilitar a serialização no Hive.
@immutable
class MaintenanceRecord {
  static const List<String> categories = [
    'Mecânica',
    'Elétrica',
    'Estética',
    'Suspensão',
    'Freios',
    'Óleo & Filtros',
    'Pneus',
    'Outros',
  ];

  final String id;
  final String titulo;
  final DateTime data;
  final int quilometragem;
  final double custo;
  final String categoria;
  final String observacoes;

  const MaintenanceRecord({
    required this.id,
    required this.titulo,
    required this.data,
    required this.quilometragem,
    required this.custo,
    required this.categoria,
    this.observacoes = '',
  });

  MaintenanceRecord copyWith({
    String? id,
    String? titulo,
    DateTime? data,
    int? quilometragem,
    double? custo,
    String? categoria,
    String? observacoes,
  }) {
    return MaintenanceRecord(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      data: data ?? this.data,
      quilometragem: quilometragem ?? this.quilometragem,
      custo: custo ?? this.custo,
      categoria: categoria ?? this.categoria,
      observacoes: observacoes ?? this.observacoes,
    );
  }

  /// Converte o registro para [Map] compatível com armazenamento NoSQL no Hive.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'data': data.toIso8601String(),
      'quilometragem': quilometragem,
      'custo': custo,
      'categoria': categoria,
      'observacoes': observacoes,
    };
  }

  /// Reconstrói o objeto a partir de um [Map] armazenado no Hive.
  factory MaintenanceRecord.fromMap(Map<String, dynamic> map) {
    return MaintenanceRecord(
      id: map['id'] as String,
      titulo: map['titulo'] as String,
      data: DateTime.parse(map['data'] as String),
      quilometragem: (map['quilometragem'] as num).toInt(),
      custo: (map['custo'] as num).toDouble(),
      categoria: map['categoria'] as String,
      observacoes: (map['observacoes'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceRecord && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MaintenanceRecord(id: $id, titulo: $titulo, custo: $custo, km: $quilometragem)';
  }
}
