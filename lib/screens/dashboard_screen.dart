import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/dashboard_controller.dart';
import '../models/vehicle.dart';
import '../widgets/maintenance_list_tile.dart';
import '../widgets/total_investment_card.dart';
import '../widgets/vehicle_form_dialog.dart';
import '../widgets/vehicle_header_card.dart';
import 'maintenance_detail_screen.dart';
import 'maintenance_form_screen.dart';

/// Tela 1: Dashboard (Home) do GarageLog.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardController>().loadData();
    });
  }

  Future<void> _openVehicleDialog(BuildContext context) async {
    final controller = context.read<DashboardController>();
    final updatedVehicle = await showDialog<Vehicle>(
      context: context,
      builder: (_) => VehicleFormDialog(initialVehicle: controller.vehicle),
    );

    if (updatedVehicle != null && context.mounted) {
      await controller.saveVehicle(updatedVehicle);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veículo "${updatedVehicle.displayName}" salvo.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openNewMaintenanceForm(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MaintenanceFormScreen(),
      ),
    );
  }

  Future<void> _openDetails(BuildContext context, String recordId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaintenanceDetailScreen(recordId: recordId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.build_circle_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            const Text(
              'GarageLog',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
      ),
      body: Consumer<DashboardController>(
        builder: (context, controller, child) {
          if (controller.isLoading && controller.records.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null && controller.records.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.errorMessage!,
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: controller.loadData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.loadData,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                // Cadastro / Identificação do Veículo
                VehicleHeaderCard(
                  vehicle: controller.vehicle,
                  onEditPressed: () => _openVehicleDialog(context),
                ),

                const SizedBox(height: 16),

                // Card de resumo: "Total investido: R$ X"
                TotalInvestmentCard(
                  totalAmount: controller.totalInvested,
                  recordsCount: controller.totalRecordsCount,
                ),

                const SizedBox(height: 24),

                // Cabeçalho da Timeline de Manutenções
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Histórico de Manutenções',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      controller.records.length == 1
                          ? '1 item'
                          : '${controller.records.length} itens',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (controller.records.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.handyman_outlined,
                            size: 64,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Nenhuma manutenção registrada ainda.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Toque em "Nova Manutenção" para começar seu diário.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...controller.records.map((record) {
                    return MaintenanceListTile(
                      record: record,
                      onTap: () => _openDetails(context, record.id),
                    );
                  }),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewMaintenanceForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova Manutenção'),
      ),
    );
  }
}
