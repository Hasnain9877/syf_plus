import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/market_api_service.dart';

class MarketLocationResult {
  const MarketLocationResult({
    required this.zoneId,
    required this.zoneName,
    required this.latitude,
    required this.longitude,
  });

  final int zoneId;
  final String zoneName;
  final double latitude;
  final double longitude;
}

class MarketLocationPicker extends StatefulWidget {
  const MarketLocationPicker({super.key, required this.api});

  final MarketApiService api;

  @override
  State<MarketLocationPicker> createState() => _MarketLocationPickerState();
}

class _MarketLocationPickerState extends State<MarketLocationPicker> {
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _detectAndContinue();
  }

  Future<void> _detectAndContinue() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Turn on location services to continue.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Location permission is required to open Marketplace.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission is permanently denied. Enable it in your phone settings, then try again.',
        );
      }

      final current = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final data = await widget.api.bootstrap(
        latitude: current.latitude,
        longitude: current.longitude,
      );
      final rawZone = data['selected_zone'];
      final zone = rawZone is Map
          ? Map<String, dynamic>.from(rawZone)
          : null;
      final zoneId = zone == null ? null : int.tryParse('${zone['id']}');

      if (zone == null || zoneId == null) {
        throw Exception(
          'Marketplace is not yet available in your current location.',
        );
      }

      if (!mounted) return;
      Navigator.pop(
        context,
        MarketLocationResult(
          zoneId: zoneId,
          zoneName: '${zone['name'] ?? 'Marketplace zone'}',
          latitude: current.latitude,
          longitude: current.longitude,
        ),
      );
    } catch (exception) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = exception.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  Future<void> _openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !loading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Marketplace location'),
          automaticallyImplyLeading: !loading,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: loading
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 18),
                      Text(
                        'Detecting your location and finding your Marketplace zone…',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_off_rounded,
                        size: 68,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        error ?? 'Unable to detect your Marketplace location.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _detectAndContinue,
                        icon: const Icon(Icons.my_location_rounded),
                        label: const Text('Detect current location again'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _openLocationSettings,
                        child: const Text('Open location settings'),
                      ),
                      TextButton(
                        onPressed: _openAppSettings,
                        child: const Text('Open app permission settings'),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
