import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controllers/dashboard_controller.dart';
import '../models/maintenance_record.dart';
import '../widgets/maintenance_list_tile.dart';
import 'maintenance_form_screen.dart';

/// Tela 3: Detalhes da Manutenção (Read / Edit / Delete).
class MaintenanceDetailScreen extends StatelessWidget {
  final String recordId;

  const MaintenanceDetailScreen({
    super.key,
    required this.recordId,
  });

  Future<void> _confirmAndDelete(
    BuildContext context,
    MaintenanceRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir manutenção?'),
        content: Text(
          'Deseja remover "${record.titulo}" do histórico? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<DashboardController>().removeRecord(record.id);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${record.titulo}" excluído.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _openEditForm(BuildContext context, MaintenanceRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaintenanceFormScreen(existingRecord: record),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormatter = DateFormat('dd/MM/yyyy');
    final currencyFormatter = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    );
    final numberFormatter = NumberFormat('#,###', 'pt_BR');

    return Consumer<DashboardController>(
      builder: (context, controller, child) {
        final record = controller.findById(recordId);

        if (record == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalhes da Manutenção')),
            body: const Center(
              child: Text('Registro não encontrado.'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalhes da Manutenção'),
            actions: [
              // Ícone de lápis para Editar
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Editar',
                onPressed: () => _openEditForm(context, record),
              ),
              // Ícone de lixeira para Excluir
              IconButton(
                icon: const Icon(Icons.delete),
                tooltip: 'Excluir',
                onPressed: () => _confirmAndDelete(context, record),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Card principal com Título, Categoria e Custo
              Card(
                elevation: 0,
                color: theme.colorScheme.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: theme.colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.12),
                            foregroundColor:
                                theme.colorScheme.onPrimaryContainer,
                            child: Icon(
                              MaintenanceListTile.iconForCategory(
                                record.categoria,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Chip(
                            label: Text(record.categoria),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        record.titulo,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currencyFormatter.format(record.custo),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Card com Data e Quilometragem
              Card(
                elevation: 0.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: const Text('Data do serviço'),
                      subtitle: Text(
                        dateFormatter.format(record.data),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.speed),
                      title: const Text('Quilometragem registrada'),
                      subtitle: Text(
                        '${numberFormatter.format(record.quilometragem)} km',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Card com Observações
              Card(
                elevation: 0.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notes_outlined,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Observações',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        record.observacoes.isNotEmpty
                            ? record.observacoes
                            : 'Nenhuma observação registrada para este serviço.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: record.observacoes.isNotEmpty
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                          fontStyle: record.observacoes.isNotEmpty
                              ? FontStyle.normal
                              : FontStyle.italic,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
