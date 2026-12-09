import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/equipo_model.dart';

class InventarioDB {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final ruta = join(await getDatabasesPath(), 'inventario_ti.db');
    _db = await openDatabase(
      ruta,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE equipos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            codigo TEXT NOT NULL,
            nombre TEXT NOT NULL,
            categoria TEXT NOT NULL,
            estado TEXT NOT NULL,
            ruta_foto TEXT,
            fecha_registro TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<int> insertar(Equipo equipo) async {
    final db = await database;
    return db.insert('equipos', equipo.toMap());
  }

  static Future<List<Equipo>> listar() async {
    final db = await database;
    final mapas = await db.query('equipos', orderBy: 'id DESC');
    return mapas.map((m) => Equipo.fromMap(m)).toList();
  }

  static Future<int> eliminar(int id) async {
    final db = await database;
    return db.delete('equipos', where: 'id = ?', whereArgs: [id]);
  }
}