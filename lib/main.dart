import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const PuntosInteresApp());
}

class PuntosInteresApp extends StatelessWidget {
  const PuntosInteresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Práctica 08 - GPS y Puntos de Interés',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const PuntosInteresScreen(),
    );
  }
}

class PuntoInteres {
  final String nombre;
  final double latitud;
  final double longitud;

  const PuntoInteres({
    required this.nombre,
    required this.latitud,
    required this.longitud,
  });
}

class PuntosInteresScreen extends StatefulWidget {
  const PuntosInteresScreen({super.key});

  @override
  State<PuntosInteresScreen> createState() => _PuntosInteresScreenState();
}

class _PuntosInteresScreenState extends State<PuntosInteresScreen> {
  Position? _posicionActual;
  String _estadoGps = 'Presiona el botón para obtener tu ubicación actual';
  bool _cargandoGps = false;

  // Lista con 3 ubicaciones iniciales (puedes agregar más con el botón +)
  final List<PuntoInteres> _puntos = [
    const PuntoInteres(
      nombre: 'ITESCAM (Campus Hecelchakán)',
      latitud: 20.1764,
      longitud: -90.1342,
    ),
    const PuntoInteres(
      nombre: 'Parque Principal Hecelchakán',
      latitud: 20.1778,
      longitud: -90.1353,
    ),
    const PuntoInteres(
      nombre: 'Catedral de Campeche',
      latitud: 19.8454,
      longitud: -90.5364,
    ),
  ];

  Future<void> _obtenerUbicacion() async {
    setState(() {
      _cargandoGps = true;
      _estadoGps = 'Verificando servicio y permisos de ubicación...';
    });

    try {
      // 1. Verificar si el servicio de ubicación (GPS) está encendido
      final servicioActivo = await Geolocator.isLocationServiceEnabled();
      if (!servicioActivo) {
        setState(() {
          _estadoGps =
              'El servicio de ubicación (GPS) está desactivado. Enciéndelo.';
          _cargandoGps = false;
        });
        return;
      }

      // 2. Verificar y solicitar permisos en tiempo de ejecución
      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
        if (permiso == LocationPermission.denied) {
          setState(() {
            _estadoGps = 'Permiso de ubicación denegado por el usuario.';
            _cargandoGps = false;
          });
          return;
        }
      }

      if (permiso == LocationPermission.deniedForever) {
        setState(() {
          _estadoGps = 'Permiso denegado permanentemente. Habilítalo desde los ajustes de la app.';
          _cargandoGps = false;
        });
        return;
      }

      // 3. Obtener coordenadas actuales
      final posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _posicionActual = posicion;
        _estadoGps = 'Ubicación actual obtenida correctamente';
        _cargandoGps = false;
      });
    } catch (e) {
      setState(() {
        _estadoGps = 'Error al obtener ubicación: $e';
        _cargandoGps = false;
      });
    }
  }

  Future<void> _abrirEnMapa(double lat, double lng) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    final lanzado = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!lanzado && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir la aplicación de mapas.'),
        ),
      );
    }
  }

  String _formatearDistancia(double latDestino, double lngDestino) {
    if (_posicionActual == null) {
      return 'Obtén tu GPS para calcular distancia';
    }
    final metros = Geolocator.distanceBetween(
      _posicionActual!.latitude,
      _posicionActual!.longitude,
      latDestino,
      lngDestino,
    );

    if (metros >= 1000) {
      return '${(metros / 1000).toStringAsFixed(2)} km de distancia';
    }
    return '${metros.toStringAsFixed(1)} m de distancia';
  }

  Future<void> _mostrarDialogoAgregarPunto() async {
    final nombreCtrl = TextEditingController();
    final latCtrl = TextEditingController(
      text: _posicionActual != null
          ? _posicionActual!.latitude.toStringAsFixed(6)
          : '',
    );
    final lngCtrl = TextEditingController(
      text: _posicionActual != null
          ? _posicionActual!.longitude.toStringAsFixed(6)
          : '',
    );

    final agregado = await showDialog<PuntoInteres>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Guardar Punto de Interés'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del lugar *',
                  hintText: 'Ej. Biblioteca, Cafetería...',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: latCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Latitud *'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: lngCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Longitud *'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final nombre = nombreCtrl.text.trim();
              final lat = double.tryParse(latCtrl.text.trim());
              final lng = double.tryParse(lngCtrl.text.trim());
              if (nombre.isNotEmpty && lat != null && lng != null) {
                Navigator.pop(
                  ctx,
                  PuntoInteres(nombre: nombre, latitud: lat, longitud: lng),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (agregado != null) {
      setState(() {
        _puntos.insert(0, agregado);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS y Puntos de Interés'),
        actions: [
          if (_posicionActual != null)
            IconButton(
              icon: const Icon(Icons.map),
              tooltip: 'Ver mi ubicación en Google Maps',
              onPressed: () => _abrirEnMapa(
                _posicionActual!.latitude,
                _posicionActual!.longitude,
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarDialogoAgregarPunto,
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Guardar lugar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tarjeta de ubicación actual
            Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.my_location,
                          size: 32,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _estadoGps,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    if (_posicionActual != null) ...[
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            'Lat: ${_posicionActual!.latitude.toStringAsFixed(5)}',
                          ),
                          Text(
                            'Lng: ${_posicionActual!.longitude.toStringAsFixed(5)}',
                          ),
                          Text(
                            '±${_posicionActual!.accuracy.toStringAsFixed(1)} m',
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _cargandoGps ? null : _obtenerUbicacion,
                            icon: _cargandoGps
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.gps_fixed),
                            label: Text(
                              _cargandoGps
                                  ? 'Obteniendo...'
                                  : 'Obtener Ubicación',
                            ),
                          ),
                        ),
                        if (_posicionActual != null) ...[
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () => _abrirEnMapa(
                              _posicionActual!.latitude,
                              _posicionActual!.longitude,
                            ),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Mapa'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Puntos de interés guardados (${_puntos.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),

            // Lista de puntos con cálculo de distancia
            Expanded(
              child: ListView.builder(
                itemCount: _puntos.length,
                itemBuilder: (context, index) {
                  final punto = _puntos[index];
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.place)),
                      title: Text(
                        punto.nombre,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lat: ${punto.latitud.toStringAsFixed(4)}, Lng: ${punto.longitud.toStringAsFixed(4)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            _formatearDistancia(punto.latitud, punto.longitud),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _posicionActual != null
                                  ? Colors.teal
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.directions, color: Colors.blue),
                        tooltip: 'Abrir en Google Maps',
                        onPressed: () =>
                            _abrirEnMapa(punto.latitud, punto.longitud),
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
