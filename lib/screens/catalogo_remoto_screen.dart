import 'package:flutter/material.dart';
import '../services/api_catalogo_service.dart';

class CatalogoRemotoScreen extends StatefulWidget {
  const CatalogoRemotoScreen({super.key});

  @override
  State<CatalogoRemotoScreen> createState() => _CatalogoRemotoScreenState();
}

class _CatalogoRemotoScreenState extends State<CatalogoRemotoScreen> {
  late Future<List> _futureProveedores;

  @override
  void initState() {
    super.initState();
    _futureProveedores = ApiCatalogoService.obtenerProveedoresRemotos();
  }

  void _reintentar() {
    setState(() {
      _futureProveedores = ApiCatalogoService.obtenerProveedoresRemotos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proveedores TI (API REST)')),
      body: FutureBuilder<List>(
        future: _futureProveedores,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 56, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudo conectar al servidor:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _reintentar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final lista = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final item = lista[index];
              final empresa = item['company']?['name'] ?? 'Proveedor';
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.business)),
                  title: Text(empresa, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Contacto: ${item['name']}\nTel: ${item['phone']}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}