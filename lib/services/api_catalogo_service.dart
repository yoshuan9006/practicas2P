import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiCatalogoService {
  static const String _url = 'https://jsonplaceholder.typicode.com/users';

  static Future<List<dynamic>> obtenerProveedoresRemotos() async {
    final respuesta = await http
        .get(Uri.parse(_url))
        .timeout(const Duration(seconds: 10));

    if (respuesta.statusCode == 200) {
      final List<dynamic> datos = jsonDecode(respuesta.body);
      return datos.cast<dynamic>();
    } else {
      throw Exception('Error del servidor remoto (HTTP ${respuesta.statusCode})');
    }
  }
}