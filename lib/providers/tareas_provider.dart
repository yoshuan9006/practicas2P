import 'package:flutter/foundation.dart';

import '../models/tarea_model.dart';
import '../services/tareas_db.dart';
import '../services/preferencias_service.dart';

class TareasProvider extends ChangeNotifier {
  List<Tarea> _tareas = [];
  String _filtroActual = 'todas';
  String _nombreUsuario = 'Estudiante ITESCAM';
  Tarea? _tareaEnEdicion;
  bool _cargando = false;

  List<Tarea> get tareas => _tareas;
  String get filtroActual => _filtroActual;
  String get nombreUsuario => _nombreUsuario;
  Tarea? get tareaEnEdicion => _tareaEnEdicion;
  bool get cargando => _cargando;

  Future<void> inicializar() async {
    _cargando = true;
    notifyListeners();

    _filtroActual = await PreferenciasService.leerFiltro();
    _nombreUsuario = await PreferenciasService.leerUsuario();
    _tareas = await TareasDB.listar(filtro: _filtroActual);

    _cargando = false;
    notifyListeners();
  }

  Future<void> guardarTarea(String titulo, String descripcion) async {
    if (_tareaEnEdicion == null) {
      final nueva = Tarea(
        titulo: titulo,
        descripcion: descripcion,
        fechaCreacion: DateTime.now(),
      );
      await TareasDB.insertar(nueva);
    } else {
      final editada = Tarea(
        id: _tareaEnEdicion!.id,
        titulo: titulo,
        descripcion: descripcion,
        completada: _tareaEnEdicion!.completada,
        fechaCreacion: _tareaEnEdicion!.fechaCreacion,
      );
      await TareasDB.actualizar(editada);
      _tareaEnEdicion = null;
    }
    await _recargarLista();
  }

  Future<void> alternarCompletada(Tarea tarea) async {
    final actualizada = Tarea(
      id: tarea.id,
      titulo: tarea.titulo,
      descripcion: tarea.descripcion,
      completada: !tarea.completada,
      fechaCreacion: tarea.fechaCreacion,
    );
    await TareasDB.actualizar(actualizada);
    await _recargarLista();
  }

  Future<void> eliminarTarea(int id) async {
    await TareasDB.eliminar(id);
    if (_tareaEnEdicion?.id == id) {
      _tareaEnEdicion = null;
    }
    await _recargarLista();
  }

  void seleccionarParaEditar(Tarea? tarea) {
    _tareaEnEdicion = tarea;
    notifyListeners();
  }

  Future<void> cambiarFiltro(String nuevoFiltro) async {
    _filtroActual = nuevoFiltro;
    await PreferenciasService.guardarFiltro(nuevoFiltro);
    await _recargarLista();
  }

  Future<void> cambiarUsuario(String nuevoNombre) async {
    _nombreUsuario = nuevoNombre;
    await PreferenciasService.guardarUsuario(nuevoNombre);
    notifyListeners();
  }

  Future<void> _recargarLista() async {
    _tareas = await TareasDB.listar(filtro: _filtroActual);
    notifyListeners();
  }
}
