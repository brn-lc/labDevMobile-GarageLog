import 'package:flutter/material.dart';
import '../models/vehicle.dart';

/// Card compacto no topo do Dashboard exibindo o veículo cadastrado
/// (Modelo e Ano) com acesso rápido à edição/cadastro.
class VehicleHeaderCard extends StatelessWidget {
  final Vehicle? vehicle;
  final VoidCallback onEditPressed;

  const VehicleHeaderCard({
    super.key,
    required this.vehicle,
    required this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasVehicle = vehicle != null;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.onPrimaryContainer,
          child: const Icon(Icons.directions_car),
        ),
        title: Text(
          hasVehicle ? vehicle!.modelo : 'Nenhum veículo cadastrado',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          hasVehicle
              ? 'Ano ${vehicle!.ano}'
              : 'Toque para cadastrar modelo e ano',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: IconButton(
          icon: Icon(hasVehicle ? Icons.edit_outlined : Icons.add_circle_outline),
          tooltip: hasVehicle ? 'Editar veículo' : 'Cadastrar veículo',
          onPressed: onEditPressed,
        ),
        onTap: onEditPressed,
      ),
    );
  }
}
