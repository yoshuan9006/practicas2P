import 'dart:io';
import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../services/inventario_db.dart';

String _formatearFecha(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  final hora = fecha.hour.toString().padLeft(2, '0');
  final minuto = fecha.minute.toString().padLeft(2, '0');
  final segundo = fecha.second.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year} $hora:$minuto:$segundo';
}

class DetalleEquipoScreen extends StatelessWidget {
  final Equipo equipo;

  const DetalleEquipoScreen({super.key, required this.equipo});

  Future<void> _eliminar(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: Text('¿Deseas dar de baja el equipo ${equipo.codigo}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true && equipo.id != null) {
      await InventarioDB.eliminar(equipo.id!);
      if (context.mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fecha = _formatearFecha(equipo.fechaRegistro);

    return Scaffold(
      appBar: AppBar(
        title: Text(equipo.codigo),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _eliminar(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (equipo.rutaFoto != null && File(equipo.rutaFoto!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(equipo.rutaFoto!), height: 240, fit: BoxFit.cover),
            )
          else
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(child: Icon(Icons.devices, size: 64, color: Colors.grey)),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(equipo.nombre, style: Theme.of(context).textTheme.headlineSmall),
                  const Divider(height: 20),
                  Text('Código: ${equipo.codigo}', style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 6),
                  Text('Categoría: ${equipo.categoria}', style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 6),
                  Text('Estado: ${equipo.estado}', style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 6),
                  Text('Fecha de auditoría: $fecha', style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}