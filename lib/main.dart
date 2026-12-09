import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  runApp(const BitacoraInspeccionApp());
}

class BitacoraInspeccionApp extends StatelessWidget {
  const BitacoraInspeccionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Práctica 09 - Bitácora de Inspección',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const BitacoraScreen(),
    );
  }
}

class RegistroEvidencia {
  final String titulo;
  final String rutaImagen;
  final DateTime fechaHora;
  final double accelX;
  final double accelY;
  final double accelZ;
  final double gyroX;
  final double gyroY;
  final double gyroZ;

  const RegistroEvidencia({
    required this.titulo,
    required this.rutaImagen,
    required this.fechaHora,
    required this.accelX,
    required this.accelY,
    required this.accelZ,
    required this.gyroX,
    required this.gyroY,
    required this.gyroZ,
  });
}

class BitacoraScreen extends StatefulWidget {
  const BitacoraScreen({super.key});

  @override
  State<BitacoraScreen> createState() => _BitacoraScreenState();
}

class _BitacoraScreenState extends State<BitacoraScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _notaCtrl = TextEditingController();
  final List<RegistroEvidencia> _bitacora = [];

  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  double _ax = 0.0, _ay = 0.0, _az = 0.0;
  double _gx = 0.0, _gy = 0.0, _gz = 0.0;
  String _estadoCamara = 'Listo para capturar evidencia';

  @override
  void initState() {
    super.initState();
    _iniciarSensores();
  }

  void _iniciarSensores() {
    _accelSub = accelerometerEventStream().listen(
      (event) {
        if (mounted) {
          setState(() {
            _ax = event.x;
            _ay = event.y;
            _az = event.z;
          });
        }
      },
      onError: (_) {},
    );

    _gyroSub = gyroscopeEventStream().listen(
      (event) {
        if (mounted) {
          setState(() {
            _gx = event.x;
            _gy = event.y;
            _gz = event.z;
          });
        }
      },
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _notaCtrl.dispose();
    super.dispose();
  }

  Future<void> _capturarEvidencia(ImageSource fuente) async {
    try {
      final XFile? archivo = await _picker.pickImage(
        source: fuente,
        imageQuality: 75,
      );

      // Manejo explícito de cancelación por el usuario
      if (archivo == null) {
        if (mounted) {
          setState(() {
            _estadoCamara = 'Captura cancelada por el usuario.';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se tomó ninguna fotografía.')),
          );
        }
        return;
      }

      final titulo = _notaCtrl.text.trim().isEmpty
          ? 'Inspección #${_bitacora.length + 1}'
          : _notaCtrl.text.trim();

      final nuevoRegistro = RegistroEvidencia(
        titulo: titulo,
        rutaImagen: archivo.path,
        fechaHora: DateTime.now(),
        accelX: _ax,
        accelY: _ay,
        accelZ: _az,
        gyroX: _gx,
        gyroY: _gy,
        gyroZ: _gz,
      );

      setState(() {
        _bitacora.insert(0, nuevoRegistro);
        _notaCtrl.clear();
        _estadoCamara = 'Evidencia registrada correctamente.';
      });
    } on PlatformException catch (e) {
      // Manejo de permisos denegados o cámara no disponible
      setState(() {
        _estadoCamara = 'Permiso denegado o cámara no disponible (${e.code}).';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error de hardware/permisos: ${e.message ?? e.code}')),
        );
      }
    } catch (e) {
      setState(() {
        _estadoCamara = 'Error inesperado al acceder a la cámara.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bitácora de Inspección'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Panel en vivo de Acelerómetro y Giroscopio
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.sensors, color: Colors.deepOrange),
                      SizedBox(width: 8),
                      Text(
                        'Lectura de Sensores en Tiempo Real',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Acelerómetro (m/s²)',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            Text('X: ${_ax.toStringAsFixed(2)}'),
                            Text('Y: ${_ay.toStringAsFixed(2)}'),
                            Text('Z: ${_az.toStringAsFixed(2)}'),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Giroscopio (rad/s)',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            Text('X: ${_gx.toStringAsFixed(2)}'),
                            Text('Y: ${_gy.toStringAsFixed(2)}'),
                            Text('Z: ${_gz.toStringAsFixed(2)}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Controles de captura de evidencia
          TextField(
            controller: _notaCtrl,
            decoration: const InputDecoration(
              labelText: 'Descripción o punto de inspección (opcional)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.edit_note),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _capturarEvidencia(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Tomar Fotografía'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _capturarEvidencia(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galería'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Estado: $_estadoCamara',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          const Divider(height: 20),

          // Tarjetas de evidencia registradas
          Text(
            'Registros en Bitácora (${_bitacora.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_bitacora.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24.0),
              child: Center(
                child: Text('Aún no hay inspecciones registradas. Captura una foto para iniciar.'),
              ),
            )
          else
            ..._bitacora.map((item) {
              final fechaTexto = DateFormat('dd/MM/yyyy HH:mm:ss').format(item.fechaHora);
              return Card(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.file(
                      File(item.rutaImagen),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.titulo,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                fechaTexto,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                          const Divider(),
                          Text(
                            'Acelerómetro -> X: ${item.accelX.toStringAsFixed(2)}, '
                            'Y: ${item.accelY.toStringAsFixed(2)}, '
                            'Z: ${item.accelZ.toStringAsFixed(2)} m/s²',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            'Giroscopio -> X: ${item.gyroX.toStringAsFixed(2)}, '
                            'Y: ${item.gyroY.toStringAsFixed(2)}, '
                            'Z: ${item.gyroZ.toStringAsFixed(2)} rad/s',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}