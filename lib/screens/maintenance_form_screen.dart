import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controllers/dashboard_controller.dart';
import '../models/maintenance_record.dart';

/// Tela 2: Formulário de Novo Serviço (Create / Update).
class MaintenanceFormScreen extends StatefulWidget {
  final MaintenanceRecord? existingRecord;

  const MaintenanceFormScreen({
    super.key,
    this.existingRecord,
  });

  @override
  State<MaintenanceFormScreen> createState() => _MaintenanceFormScreenState();
}

class _MaintenanceFormScreenState extends State<MaintenanceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _tituloController;
  late final TextEditingController _kmController;
  late final TextEditingController _custoController;
  late final TextEditingController _observacoesController;

  late DateTime _selectedDate;
  late String _selectedCategory;
  bool _isSaving = false;

  bool get _isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final record = widget.existingRecord;

    _tituloController = TextEditingController(text: record?.titulo ?? '');
    _kmController = TextEditingController(
      text: record != null ? record.quilometragem.toString() : '',
    );
    _custoController = TextEditingController(
      text: record != null
          ? record.custo.toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );
    _observacoesController = TextEditingController(
      text: record?.observacoes ?? '',
    );

    _selectedDate = record?.data ?? DateTime.now();
    _selectedCategory = record?.categoria ?? MaintenanceRecord.categories.first;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _kmController.dispose();
    _custoController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('pt', 'BR'),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  double? _parseCurrency(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final normalized = trimmed.contains(',')
        ? trimmed.replaceAll('.', '').replaceAll(',', '.')
        : trimmed;
    return double.tryParse(normalized);
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final controller = context.read<DashboardController>();
      final parsedCost = _parseCurrency(_custoController.text)!;
      final parsedKm = int.parse(_kmController.text.trim());

      final record = MaintenanceRecord(
        id: _isEditing
            ? widget.existingRecord!.id
            : DateTime.now().microsecondsSinceEpoch.toString(),
        titulo: _tituloController.text.trim(),
        data: _selectedDate,
        quilometragem: parsedKm,
        custo: parsedCost,
        categoria: _selectedCategory,
        observacoes: _observacoesController.text.trim(),
      );

      if (_isEditing) {
        await controller.updateRecord(record);
      } else {
        await controller.addRecord(record);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Manutenção atualizada com sucesso.'
                : 'Manutenção registrada com sucesso.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao salvar a manutenção. Tente novamente.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy');
    final categories = List<String>.from(MaintenanceRecord.categories);
    if (!categories.contains(_selectedCategory)) {
      categories.add(_selectedCategory);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Serviço' : 'Novo Serviço'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nome do serviço (Título)
            TextFormField(
              controller: _tituloController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nome do serviço',
                hintText: 'Ex: Troca do radiador, Pastilhas de freio',
                prefixIcon: Icon(Icons.build_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe o nome do serviço.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Categoria (DropdownButtonFormField)
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Data da manutenção
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Data',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  suffixIcon: Icon(Icons.edit_calendar_outlined),
                  border: OutlineInputBorder(),
                ),
                child: Text(dateFormatter.format(_selectedDate)),
              ),
            ),
            const SizedBox(height: 16),

            // Km atual e Custo lado a lado
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _kmController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Km atual',
                      hintText: 'Ex: 145000',
                      prefixIcon: Icon(Icons.speed),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o Km.';
                      }
                      final km = int.tryParse(value.trim());
                      if (km == null || km < 0) {
                        return 'Km inválido.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _custoController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Custo (R\$)',
                      hintText: 'Ex: 250,00',
                      prefixIcon: Icon(Icons.attach_money),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o custo.';
                      }
                      final cost = _parseCurrency(value);
                      if (cost == null || cost < 0) {
                        return 'Valor inválido.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Observações
            TextFormField(
              controller: _observacoesController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Observações',
                hintText:
                    'Marca da peça, oficina, código do componente, garantia...',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 60),
                  child: Icon(Icons.notes_outlined),
                ),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Botão Salvar
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveForm,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isEditing ? 'Salvar Alterações' : 'Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
