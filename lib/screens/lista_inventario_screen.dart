import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../services/inventario_db.dart';
import '../widgets/tarjeta_equipo_widget.dart';
import 'catalogo_remoto_screen.dart';
import 'detalle_equipo_screen.dart';
import 'registro_equipo_screen.dart';

class ListaInventarioScreen extends StatefulWidget {
  const ListaInventarioScreen({super.key});

  @override
  State<ListaInventarioScreen> createState() => _ListaInventarioScreenState();
}

class _ListaInventarioScreenState extends State<ListaInventarioScreen> {
  List<Equipo> _equipos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarInventario();
  }

  Future<void> _cargarInventario() async {
    setState(() => _cargando = true);
    final lista = await InventarioDB.listar();
    if (mounted) {
      setState(() {
        _equipos = lista;
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario TI Offline'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: 'Proveedores API REST',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CatalogoRemotoScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final guardado = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const RegistroEquipoScreen()),
          );
          if (guardado == true) _cargarInventario();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Equipo'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _equipos.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Text(
                      'No hay equipos registrados localmente.\nPresiona "Nuevo Equipo" para agregar uno.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _cargarInventario,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: _equipos.length,
                    itemBuilder: (context, index) {
                      final eq = _equipos[index];
                      return TarjetaEquipoWidget(
                        equipo: eq,
                        onTap: () async {
                          final eliminado = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetalleEquipoScreen(equipo: eq),
                            ),
                          );
                          if (eliminado == true) _cargarInventario();
                        },
                      );
                    },
                  ),
                ),
    );
  }
}