import 'package:flutter/material.dart';

import 'database/tareas_db.dart';
import 'services/preferencias_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GestorTareasApp());
}

class GestorTareasApp extends StatelessWidget {
  const GestorTareasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestor Offline de Tareas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TareasScreen(),
    );
  }
}

class TareasScreen extends StatefulWidget {
  const TareasScreen({super.key});

  @override
  State<TareasScreen> createState() => _TareasScreenState();
}

class _TareasScreenState extends State<TareasScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  List<Map<String, dynamic>> _tareas = [];
  int? _idEditando;
  String _filtroActual = 'todas';
  String _nombreUsuario = 'Cargando...';

  @override
  void initState() {
    super.initState();
    _inicializarDatos();
  }

  Future<void> _inicializarDatos() async {
    final filtroGuardado = await PreferenciasService.leerFiltro();
    final usuarioGuardado = await PreferenciasService.leerUsuario();
    setState(() {
      _filtroActual = filtroGuardado;
      _nombreUsuario = usuarioGuardado;
    });
    await _cargarTareas();
  }

  Future<void> _cargarTareas() async {
    final lista = await TareasDB.listar(filtro: _filtroActual);
    setState(() {
      _tareas = lista;
    });
  }

  Future<void> _guardarTarea() async {
    if (!_formKey.currentState!.validate()) return;

    final titulo = _tituloCtrl.text.trim();
    final desc = _descCtrl.text.trim();

    if (_idEditando == null) {
      await TareasDB.insertar(titulo, desc);
      _mostrarMensaje('Tarea agregada localmente');
    } else {
      await TareasDB.actualizar(_idEditando!, titulo, desc);
      _mostrarMensaje('Tarea actualizada');
    }

    _limpiarFormulario();
    await _cargarTareas();
  }

  void _prepararEdicion(Map<String, dynamic> tarea) {
    setState(() {
      _idEditando = tarea['id'] as int;
      _tituloCtrl.text = tarea['titulo'] as String;
      _descCtrl.text = (tarea['descripcion'] ?? '') as String;
    });
  }

  void _limpiarFormulario() {
    setState(() {
      _idEditando = null;
      _tituloCtrl.clear();
      _descCtrl.clear();
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _confirmarEliminacion(int id, String titulo) async {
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
      await TareasDB.eliminar(id);
      if (_idEditando == id) _limpiarFormulario();
      await _cargarTareas();
      _mostrarMensaje('Tarea eliminada');
    }
  }

  Future<void> _cambiarFiltro(String nuevoFiltro) async {
    await PreferenciasService.guardarFiltro(nuevoFiltro);
    setState(() {
      _filtroActual = nuevoFiltro;
    });
    await _cargarTareas();
  }

  Future<void> _editarNombreUsuario() async {
    final ctrl = TextEditingController(text: _nombreUsuario);
    final nuevoNombre = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nombre de usuario'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Tu nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (nuevoNombre != null && nuevoNombre.isNotEmpty) {
      await PreferenciasService.guardarUsuario(nuevoNombre);
      setState(() => _nombreUsuario = nuevoNombre);
    }
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), duration: const Duration(seconds: 2)),
    );
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestor Offline de Tareas',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              'Usuario: $_nombreUsuario (Modo Local)',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Cambiar usuario',
            onPressed: _editarNombreUsuario,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Formulario de Alta / Edición
            Form(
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
                          onPressed: _guardarTarea,
                          icon: Icon(
                            _idEditando == null ? Icons.add : Icons.save,
                          ),
                          label: Text(
                            _idEditando == null
                                ? 'Guardar Tarea'
                                : 'Actualizar Tarea',
                          ),
                        ),
                      ),
                      if (_idEditando != null) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _limpiarFormulario,
                          child: const Text('Cancelar'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 24),

            // Filtro persistente con SharedPreferences
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'todas', label: Text('Todas')),
                ButtonSegment(value: 'pendientes', label: Text('Pendientes')),
                ButtonSegment(value: 'completadas', label: Text('Completadas')),
              ],
              selected: {_filtroActual},
              onSelectionChanged: (seleccion) =>
                  _cambiarFiltro(seleccion.first),
            ),
            const SizedBox(height: 12),

            // Lista de Tareas desde SQLite
            Expanded(
              child: _tareas.isEmpty
                  ? const Center(child: Text('No hay tareas en esta vista.'))
                  : ListView.builder(
                      itemCount: _tareas.length,
                      itemBuilder: (context, index) {
                        final t = _tareas[index];
                        final completada = (t['completada'] as int) == 1;
                        final pendienteSync =
                            (t['pendiente_sincronizar'] as int) == 1;

                        return Card(
                          child: ListTile(
                            onTap: () => _prepararEdicion(t),
                            leading: Checkbox(
                              value: completada,
                              onChanged: (valor) async {
                                await TareasDB.cambiarEstado(
                                  t['id'] as int,
                                  valor ?? false,
                                );
                                await _cargarTareas();
                              },
                            ),
                            title: Text(
                              t['titulo'] as String,
                              style: TextStyle(
                                decoration: completada
                                    ? TextDecoration.lineThrough
                                    : null,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if ((t['descripcion'] ?? '')
                                    .toString()
                                    .isNotEmpty)
                                  Text(t['descripcion'] as String),
                                if (pendienteSync)
                                  const Text(
                                    '● Guardado localmente (pendiente de sincronizar)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.orange,
                                    ),
                                  ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _confirmarEliminacion(
                                t['id'] as int,
                                t['titulo'] as String,
                              ),
                            ),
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
