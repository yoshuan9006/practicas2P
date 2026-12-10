import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tareas_provider.dart';

class FormularioTareaWidget extends StatefulWidget {
  const FormularioTareaWidget({super.key});

  @override
  State<FormularioTareaWidget> createState() => _FormularioTareaWidgetState();
}

class _FormularioTareaWidgetState extends State<FormularioTareaWidget> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  int? _ultimoIdCargado;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _procesarEnvio(TareasProvider provider) async {
    if (!_formKey.currentState!.validate()) return;
    await provider.guardarTarea(_tituloCtrl.text.trim(), _descCtrl.text.trim());
    _tituloCtrl.clear();
    _descCtrl.clear();
    _ultimoIdCargado = null;
    if (mounted) FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final tareaEditando = context.select<TareasProvider, dynamic>(
      (p) => p.tareaEnEdicion,
    );

    if (tareaEditando != null && tareaEditando.id != _ultimoIdCargado) {
      _tituloCtrl.text = tareaEditando.titulo;
      _descCtrl.text = tareaEditando.descripcion;
      _ultimoIdCargado = tareaEditando.id;
    } else if (tareaEditando == null && _ultimoIdCargado != null) {
      _tituloCtrl.clear();
      _descCtrl.clear();
      _ultimoIdCargado = null;
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _tituloCtrl,
            decoration: const InputDecoration(
              labelText: 'Título de la tarea *',
              border: OutlineInputBorder(),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'El título es obligatorio'
                : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _descCtrl,
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      _procesarEnvio(context.read<TareasProvider>()),
                  icon: Icon(tareaEditando == null ? Icons.add : Icons.save),
                  label: Text(
                    tareaEditando == null
                        ? 'Guardar Tarea'
                        : 'Actualizar Tarea',
                  ),
                ),
              ),
              if (tareaEditando != null) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => context
                      .read<TareasProvider>()
                      .seleccionarParaEditar(null),
                  child: const Text('Cancelar'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
