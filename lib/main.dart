import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/tareas_provider.dart';
import 'screens/tareas_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => TareasProvider()..inicializar(),
      child: const AppArquitectura(),
    ),
  );
}

class AppArquitectura extends StatelessWidget {
  const AppArquitectura({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Práctica 07 - Arquitectura Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const TareasScreen(),
    );
  }
}
