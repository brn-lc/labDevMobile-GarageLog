import 'package:flutter/foundation.dart';

/// Modelo de domínio que representa o veículo cadastrado no GarageLog.
@immutable
class Vehicle {
  final String modelo;
  final int ano;

  const Vehicle({
    required this.modelo,
    required this.ano,
  });

  String get displayName => '$modelo, $ano';

  Vehicle copyWith({
    String? modelo,
    int? ano,
  }) {
    return Vehicle(
      modelo: modelo ?? this.modelo,
      ano: ano ?? this.ano,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'modelo': modelo,
      'ano': ano,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      modelo: map['modelo'] as String,
      ano: (map['ano'] as num).toInt(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Vehicle && other.modelo == modelo && other.ano == ano;
  }

  @override
  int get hashCode => Object.hash(modelo, ano);

  @override
  String toString() => 'Vehicle(modelo: $modelo, ano: $ano)';
}
