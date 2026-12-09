import 'package:flutter/material.dart';
import 'screens/lista_inventario_screen.dart';
import 'services/notificaciones_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificacionesService.iniciar();
  runApp(const ProyectoIntegradorApp());
}

class ProyectoIntegradorApp extends StatelessWidget {
  const ProyectoIntegradorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Práctica 10 - Proyecto Integrador TI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const ListaInventarioScreen(),
    );
  }
}