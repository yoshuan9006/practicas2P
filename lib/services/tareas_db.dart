import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/tarea_model.dart';

class TareasDB {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final ruta = join(await getDatabasesPath(), 'tareas_v2.db');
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
            fecha_creacion TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<int> insertar(Tarea tarea) async {
    final db = await database;
    return db.insert('tareas', tarea.toMap());
  }

  static Future<List<Tarea>> listar({String filtro = 'todas'}) async {
    final db = await database;
    List<Map<String, Object?>> mapas;

    if (filtro == 'pendientes') {
      mapas = await db.query(
        'tareas',
        where: 'completada = ?',
        whereArgs: [0],
        orderBy: 'id DESC',
      );
    } else if (filtro == 'completadas') {
      mapas = await db.query(
        'tareas',
        where: 'completada = ?',
        whereArgs: [1],
        orderBy: 'id DESC',
      );
    } else {
      mapas = await db.query('tareas', orderBy: 'id DESC');
    }

    return mapas.map((m) => Tarea.fromMap(m)).toList();
  }

  static Future<int> actualizar(Tarea tarea) async {
    final db = await database;
    return db.update(
      'tareas',
      tarea.toMap(),
      where: 'id = ?',
      whereArgs: [tarea.id],
    );
  }

  static Future<int> eliminar(int id) async {
    final db = await database;
    return db.delete('tareas', where: 'id = ?', whereArgs: [id]);
  }
}
