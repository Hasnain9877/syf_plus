import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/event_model.dart';
import '../services/event_api_service.dart';
import 'event_detail_page.dart';

const _purple = Color(0xff6C2CF5);

class EventLocationSelection {
  const EventLocationSelection({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    required this.label,
  });

  final double latitude;
  final double longitude;
  final double radiusKm;
  final String label;
}

class EventLocationMapPage extends StatefulWidget {
  const EventLocationMapPage({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialRadiusKm = 25,
  });

  final double? initialLatitude;
  final double? initialLongitude;
  final double initialRadiusKm;

  @override
  State<EventLocationMapPage> createState() => _EventLocationMapPageState();
}

class _EventLocationMapPageState extends State<EventLocationMapPage> {
  final EventApiService _api = EventApiService();
  GoogleMapController? _mapController;
  Timer? _debounce;

  LatLng _center = const LatLng(-1.286389, 36.817223);
  double _radiusKm = 25;
  bool _loadingLocation = true;
  bool _loadingEvents = false;
  String? _error;
  List<EventModel> _events = const [];

  @override
  void initState() {
    super.initState();
    _radiusKm = widget.initialRadiusKm;
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _center = LatLng(widget.initialLatitude!, widget.initialLongitude!);
      _loadingLocation = false;
      _loadEvents();
    } else {
      _useCurrentLocation();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _loadingLocation = true;
      _error = null;
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        throw Exception('Turn on location services to find nearby events.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission is required to show nearby events.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _center = LatLng(position.latitude, position.longitude);
      await _mapController?.animateCamera(CameraUpdate.newLatLngZoom(_center, 12));
      await _loadEvents();
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _loadEvents() async {
    if (!mounted) return;
    setState(() {
      _loadingEvents = true;
      _error = null;
    });
    try {
      final events = await _api.events(
        latitude: _center.latitude,
        longitude: _center.longitude,
        radiusKm: _radiusKm,
      );
      if (mounted) setState(() => _events = events);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Nearby events could not be loaded. Try again.');
      }
    } finally {
      if (mounted) setState(() => _loadingEvents = false);
    }
  }

  void _onCameraIdle() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _loadEvents);
  }

  Set<Marker> get _markers => _events
      .where((event) => event.latitude != null && event.longitude != null)
      .map(
        (event) => Marker(
          markerId: MarkerId('event-${event.id}'),
          position: LatLng(event.latitude!, event.longitude!),
          infoWindow: InfoWindow(
            title: event.title,
            snippet: '${event.venue}, ${event.city}',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EventDetailPage(event: event)),
            ),
          ),
        ),
      )
      .toSet();

  void _applyLocation() {
    Navigator.pop(
      context,
      EventLocationSelection(
        latitude: _center.latitude,
        longitude: _center.longitude,
        radiusKm: _radiusKm,
        label: 'Within ${_radiusKm.round()} km',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Events near you', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: _applyLocation,
            child: const Text('Apply', style: TextStyle(color: _purple, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: 12),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            markers: _markers,
            circles: {
              Circle(
                circleId: const CircleId('event-search-radius'),
                center: _center,
                radius: _radiusKm * 1000,
                fillColor: _purple.withValues(alpha: .10),
                strokeColor: _purple.withValues(alpha: .75),
                strokeWidth: 2,
              ),
            },
            onMapCreated: (controller) {
              _mapController = controller;
              controller.animateCamera(CameraUpdate.newLatLngZoom(_center, 12));
            },
            onCameraMove: (position) => _center = position.target,
            onCameraIdle: _onCameraIdle,
          ),
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(18),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_searching_rounded, color: _purple),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            _loadingEvents
                                ? 'Searching this area…'
                                : '${_events.length} event${_events.length == 1 ? '' : 's'} within ${_radiusKm.round()} km',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Use current location',
                          onPressed: _loadingLocation ? null : _useCurrentLocation,
                          icon: const Icon(Icons.my_location_rounded, color: _purple),
                        ),
                      ],
                    ),
                    Slider(
                      value: _radiusKm,
                      min: 5,
                      max: 100,
                      divisions: 19,
                      label: '${_radiusKm.round()} km',
                      activeColor: _purple,
                      onChanged: (value) => setState(() => _radiusKm = value),
                      onChangeEnd: (_) => _loadEvents(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Center(
            child: IgnorePointer(
              child: Padding(
                padding: EdgeInsets.only(bottom: 32),
                child: Icon(Icons.location_pin, size: 44, color: _purple),
              ),
            ),
          ),
          if (_loadingLocation || _loadingEvents)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(color: _purple),
            ),
          if (_error != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 92,
              child: Material(
                color: Colors.white,
                elevation: 4,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: _purple),
                      const SizedBox(width: 10),
                      Expanded(child: Text(_error!)),
                      TextButton(onPressed: _useCurrentLocation, child: const Text('Retry')),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 18,
            child: FilledButton.icon(
              onPressed: _applyLocation,
              style: FilledButton.styleFrom(
                backgroundColor: _purple,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.search_rounded),
              label: Text('Show ${_events.length} nearby event${_events.length == 1 ? '' : 's'}'),
            ),
          ),
        ],
      ),
    );
  }
}
