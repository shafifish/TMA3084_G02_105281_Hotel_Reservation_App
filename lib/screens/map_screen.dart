import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';

import '../data/geo.dart';
import '../data/hotel.dart';
import '../data/hotel_repository.dart';
import '../map_config.dart';

/// Campus centre. Replace with the exact FCSIT pin if the tutor asks:
/// right click the faculty on Google Maps and read the coordinates.
const LatLng fcsit = LatLng(1.46829, 110.42905);

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.repository});

  final HotelRepository repository;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final MapController _map;
  List<Hotel> _hotels = <Hotel>[];
  String _message = 'Tap Locate me to find your nearest hotel.';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _map = MapController();
    _loadHotels();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _loadHotels() async {
    final List<Hotel> hotels = await widget.repository.hotels();
    if (!mounted) return;
    setState(() {
      _hotels = hotels;
      _loading = false;
    });
  }

  // Shows the given text in the status line at the foot of the screen.
  void _say(String text) {
    if (!mounted) return;
    setState(() => _message = text);
  }

  // Asks for the user's position. Each way this can fail now puts its own
  // message on screen, so the user is never left looking at a blank line
  // wondering whether the app has frozen (issue #1).
  Future<Position?> _getPosition() async {
    final bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      _say('Location services are switched off. Turn them on in your '
          'device settings to find your nearest hotel.');
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      _say('Location permission is permanently denied. Allow it for this '
          'app in Settings, then tap Locate me again.');
      return null;
    }
    if (permission == LocationPermission.denied) {
      _say('Location permission denied. The app needs your location to '
          'work out which hotel is nearest to you.');
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      _say('Could not read your location. Check that GPS has a signal '
          'and try again.');
      return null;
    }
  }

  Future<void> _locateMe() async {
    _say('Finding your location...');

    final Position? position = await _getPosition();
    if (!mounted || position == null) return;

    _map.move(LatLng(position.latitude, position.longitude), 14);

    final Hotel? nearest =
        nearestHotel(_hotels, position.latitude, position.longitude);
    if (nearest == null) {
      _say('Found your location, but there are no hotels to compare it '
          'with yet.');
      return;
    }

    final double metres = distanceMetres(
      position.latitude,
      position.longitude,
      nearest.latitude,
      nearest.longitude,
    );
    _say('Nearest hotel: ${nearest.name}, ${describeDistance(metres)}.');
  }

  Widget _button(String label, String tooltip, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tooltip(
        message: tooltip,
        child: ElevatedButton(onPressed: onPressed, child: Text(label)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find a Hotel')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                FlutterMap(
                  mapController: _map,
                  options: const MapOptions(
                    initialCenter: fcsit,
                    initialZoom: 15,
                    minZoom: 8,
                    maxZoom: 19,
                  ),
                  children: <Widget>[
                    TileLayer(
                      urlTemplate:
                          'https://api.maptiler.com/maps/openstreetmap/'
                          '{z}/{x}/{y}.jpg?key=$mapTilerKey',
                      userAgentPackageName:
                          'com.example.hotel_reservation_app',
                    ),
                    MarkerLayer(
                      rotate: true,
                      markers: <Marker>[
                        for (final Hotel hotel in _hotels)
                          Marker(
                            point: LatLng(hotel.latitude, hotel.longitude),
                            child: Tooltip(
                              message: '${hotel.name}, RM '
                                  '${hotel.pricePerNight} per night',
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                                size: 34,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _button(
                        'Back to FCSIT',
                        'Centre the map on the faculty',
                        () => _map.move(fcsit, 15),
                      ),
                      _button(
                        'Zoom in',
                        'Move one zoom level closer',
                        () => _map.move(_map.camera.center,
                            _map.camera.zoom + 1),
                      ),
                      _button(
                        'Zoom out',
                        'Move one zoom level further away',
                        () => _map.move(_map.camera.center,
                            _map.camera.zoom - 1),
                      ),
                      _button(
                        'Rotate 45',
                        'Turn the map 45 degrees clockwise',
                        () => _map.rotate(_map.camera.rotation + 45),
                      ),
                      _button(
                        'Locate me',
                        'Find your position and the nearest hotel',
                        _locateMe,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(
              _loading ? 'Loading hotels...' : _message,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
