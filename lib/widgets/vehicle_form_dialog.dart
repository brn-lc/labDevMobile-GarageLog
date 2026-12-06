import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/vehicle.dart';

/// Diálogo modal para cadastro ou edição do veículo (Modelo e Ano).
class VehicleFormDialog extends StatefulWidget {
  final Vehicle? initialVehicle;

  const VehicleFormDialog({
    super.key,
    this.initialVehicle,
  });

  @override
  State<VehicleFormDialog> createState() => _VehicleFormDialogState();
}

class _VehicleFormDialogState extends State<VehicleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _modeloController;
  late final TextEditingController _anoController;

  @override
  void initState() {
    super.initState();
    _modeloController = TextEditingController(
      text: widget.initialVehicle?.modelo ?? '',
    );
    _anoController = TextEditingController(
      text: widget.initialVehicle != null
          ? widget.initialVehicle!.ano.toString()
          : '',
    );
  }

  @override
  void dispose() {
    _modeloController.dispose();
    _anoController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final vehicle = Vehicle(
      modelo: _modeloController.text.trim(),
      ano: int.parse(_anoController.text.trim()),
    );
    Navigator.of(context).pop(vehicle);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialVehicle != null;
    final maxYear = DateTime.now().year + 1;

    return AlertDialog(
      title: Text(isEditing ? 'Editar Veículo' : 'Cadastrar Veículo'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _modeloController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Modelo',
                hintText: 'Ex: Fiat Palio',
                prefixIcon: Icon(Icons.directions_car_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe o modelo do veículo.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _anoController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: const InputDecoration(
                labelText: 'Ano',
                hintText: 'Ex: 2000',
                prefixIcon: Icon(Icons.calendar_today_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe o ano.';
                }
                final year = int.tryParse(value.trim());
                if (year == null || year < 1900 || year > maxYear) {
                  return 'Informe um ano entre 1900 e $maxYear.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
