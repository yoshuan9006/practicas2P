import 'package:shared_preferences/shared_preferences.dart';

class PreferenciasService {
  static const String _keyFiltro = 'filtro_tareas';
  static const String _keyUsuario = 'nombre_usuario';

  static Future<void> guardarFiltro(String filtro) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFiltro, filtro);
  }

  static Future<String> leerFiltro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyFiltro) ?? 'todas';
  }

  static Future<void> guardarUsuario(String nombre) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsuario, nombre);
  }

  static Future<String> leerUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsuario) ?? 'Estudiante ITESCAM';
  }
}
