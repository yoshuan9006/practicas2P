import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class TareasDB {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final ruta = join(await getDatabasesPath(), 'tareas_offline.db');
    _db = await openDatabase(
      ruta,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tareas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            descripcion TEXT,
            completada INTEGER NOT NULL DEFAULT 0,
            pendiente_sincronizar INTEGER NOT NULL DEFAULT 1
          )
        ''');
      },
    );
    return _db!;
  }

  // Crear (Alta)
  static Future<int> insertar(String titulo, String descripcion) async {
    final db = await database;
    return db.insert('tareas', {
      'titulo': titulo,
      'descripcion': descripcion,
      'completada': 0,
      'pendiente_sincronizar': 1, // Marca cambio local pendiente de subir
    });
  }

  // Consultar (Lectura con soporte de filtro)
  static Future<List<Map<String, Object?>>> listar({
    String filtro = 'todas',
  }) async {
    final db = await database;
    if (filtro == 'pendientes') {
      return db.query(
        'tareas',
        where: 'completada = ?',
        whereArgs: [0],
        orderBy: 'id DESC',
      );
    } else if (filtro == 'completadas') {
      return db.query(
        'tareas',
        where: 'completada = ?',
        whereArgs: [1],
        orderBy: 'id DESC',
      );
    }
    return db.query('tareas', orderBy: 'id DESC');
  }

  // Editar (Cambio de contenido)
  static Future<int> actualizar(
    int id,
    String titulo,
    String descripcion,
  ) async {
    final db = await database;
    return db.update(
      'tareas',
      {
        'titulo': titulo,
        'descripcion': descripcion,
        'pendiente_sincronizar': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Marcar como completada o pendiente
  static Future<int> cambiarEstado(int id, bool completada) async {
    final db = await database;
    return db.update(
      'tareas',
      {'completada': completada ? 1 : 0, 'pendiente_sincronizar': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Eliminar (Baja)
  static Future<int> eliminar(int id) async {
    final db = await database;
    return db.delete('tareas', where: 'id = ?', whereArgs: [id]);
  }
}
