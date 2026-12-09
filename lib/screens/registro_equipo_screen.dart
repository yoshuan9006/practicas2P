import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../services/inventario_db.dart';
import '../services/notificaciones_service.dart';

class RegistroEquipoScreen extends StatefulWidget {
  const RegistroEquipoScreen({super.key});

  @override
  State<RegistroEquipoScreen> createState() => _RegistroEquipoScreenState();
}

class _RegistroEquipoScreenState extends State<RegistroEquipoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();

  String _categoria = 'Cómputo';
  String _estado = 'Operativo';
  bool _guardando = false;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final nuevoEquipo = Equipo(
      codigo: _codigoCtrl.text.trim().toUpperCase(),
      nombre: _nombreCtrl.text.trim(),
      categoria: _categoria,
      estado: _estado,
      rutaFoto: null,
      fechaRegistro: DateTime.now(),
    );

    await InventarioDB.insertar(nuevoEquipo);
    await NotificacionesService.mostrarAlertaRegistro(
      nuevoEquipo.codigo,
      nuevoEquipo.nombre,
    );

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _nombreCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Equipo')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _codigoCtrl,
              decoration: const InputDecoration(
                labelText: 'Código de inventario *',
                hintText: 'Ej. INV-2026-01',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ingresa el código del activo' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre o modelo del equipo *',
                hintText: 'Ej. Laptop Dell Latitude',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Mínimo 3 caracteres' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoria,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Cómputo', child: Text('Cómputo')),
                DropdownMenuItem(value: 'Redes', child: Text('Redes y Telecomunicaciones')),
                DropdownMenuItem(value: 'Periféricos', child: Text('Periféricos')),
                DropdownMenuItem(value: 'Audiovisual', child: Text('Audiovisual')),
              ],
              onChanged: (v) => setState(() => _categoria = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _estado,
              decoration: const InputDecoration(
                labelText: 'Estado físico',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Operativo', child: Text('Operativo')),
                DropdownMenuItem(value: 'En Mantenimiento', child: Text('En Mantenimiento')),
                DropdownMenuItem(value: 'Baja', child: Text('Baja')),
              ],
              onChanged: (v) => setState(() => _estado = v!),
            ),
            const SizedBox(height: 16),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: const Icon(Icons.save),
              label: Text(_guardando ? 'Guardando...' : 'Guardar y Notificar'),
            ),
          ],
        ),
      ),
    );
  }
}