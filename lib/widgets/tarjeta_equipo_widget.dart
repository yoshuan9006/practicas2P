import 'dart:io';
import 'package:flutter/material.dart';
import '../models/equipo_model.dart';

class TarjetaEquipoWidget extends StatelessWidget {
  final Equipo equipo;
  final VoidCallback onTap;

  const TarjetaEquipoWidget({
    super.key,
    required this.equipo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final registro = equipo.fechaRegistro;
    final fecha =
      '${registro.day.toString().padLeft(2, '0')}/${registro.month.toString().padLeft(2, '0')}/${registro.year} ${registro.hour.toString().padLeft(2, '0')}:${registro.minute.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: equipo.rutaFoto != null && File(equipo.rutaFoto!).existsSync()
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(equipo.rutaFoto!),
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              )
            : const CircleAvatar(child: Icon(Icons.devices)),
        title: Text(
          '${equipo.codigo} • ${equipo.nombre}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${equipo.categoria} | Estado: ${equipo.estado}\n$fecha'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}