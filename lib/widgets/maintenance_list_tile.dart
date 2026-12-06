import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/maintenance_record.dart';

/// Item da timeline para exibição de um registro de manutenção no Dashboard.
class MaintenanceListTile extends StatelessWidget {
  final MaintenanceRecord record;
  final VoidCallback? onTap;

  const MaintenanceListTile({
    super.key,
    required this.record,
    this.onTap,
  });

  static IconData iconForCategory(String categoria) {
    final lower = categoria.toLowerCase();
    if (lower.contains('elétric') || lower.contains('eletric')) {
      return Icons.bolt;
    }
    if (lower.contains('mecânic') || lower.contains('mecanic')) {
      return Icons.build_outlined;
    }
    if (lower.contains('estétic') || lower.contains('estetic')) {
      return Icons.auto_awesome_outlined;
    }
    if (lower.contains('suspens')) return Icons.swap_vert;
    if (lower.contains('freio')) return Icons.disc_full_outlined;
    if (lower.contains('óleo') || lower.contains('oleo')) {
      return Icons.water_drop_outlined;
    }
    if (lower.contains('pneu')) return Icons.trip_origin;
    return Icons.settings_suggest_outlined;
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

    return Card(
      elevation: 0.5,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          foregroundColor: theme.colorScheme.primary,
          child: Icon(iconForCategory(record.categoria)),
        ),
        title: Text(
          record.titulo,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                dateFormatter.format(record.data),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.speed,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '${numberFormatter.format(record.quilometragem)} km',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currencyFormatter.format(record.custo),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color:
                    theme.colorScheme.secondaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                record.categoria,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
