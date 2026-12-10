import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tareas_provider.dart';
import '../widgets/formulario_tarea_widget.dart';
import '../widgets/tarjeta_tarea_widget.dart';

class TareasScreen extends StatelessWidget {
  const TareasScreen({super.key});

  Future<void> _confirmarEliminacion(
    BuildContext context,
    int id,
    String titulo,
  ) async {
    final provider = context.read<TareasProvider>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Deseas eliminar "$titulo"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await provider.eliminarTarea(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TareasProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestor Refactorizado (Provider)',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              'Usuario: ${provider.nombreUsuario}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const FormularioTareaWidget(),
            const Divider(height: 24),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'todas', label: Text('Todas')),
                ButtonSegment(value: 'pendientes', label: Text('Pendientes')),
                ButtonSegment(value: 'completadas', label: Text('Completadas')),
              ],
              selected: {provider.filtroActual},
              onSelectionChanged: (sel) => provider.cambiarFiltro(sel.first),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: provider.cargando
                  ? const Center(child: CircularProgressIndicator())
                  : provider.tareas.isEmpty
                  ? const Center(child: Text('No hay tareas registradas.'))
                  : ListView.builder(
                      itemCount: provider.tareas.length,
                      itemBuilder: (context, index) {
                        final tarea = provider.tareas[index];
                        return TarjetaTareaWidget(
                          tarea: tarea,
                          onTap: () => provider.seleccionarParaEditar(tarea),
                          onToggle: (_) => provider.alternarCompletada(tarea),
                          onDelete: () => _confirmarEliminacion(
                            context,
                            tarea.id!,
                            tarea.titulo,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
