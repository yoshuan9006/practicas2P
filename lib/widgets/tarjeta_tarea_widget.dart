import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/tarea_model.dart';

class TarjetaTareaWidget extends StatelessWidget {
  final Tarea tarea;
  final VoidCallback onTap;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onDelete;

  const TarjetaTareaWidget({
    super.key,
    required this.tarea,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final fechaFormateada = DateFormat('dd/MM/yyyy HH:mm')
        .format(tarea.fechaCreacion);

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(value: tarea.completada, onChanged: onToggle),
        title: Text(
          tarea.titulo,
          style: TextStyle(
            decoration: tarea.completada ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tarea.descripcion.isNotEmpty) Text(tarea.descripcion),
            Text(
              'Creada: $fechaFormateada',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
