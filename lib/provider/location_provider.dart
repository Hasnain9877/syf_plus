import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../utils/constant.dart';

class LocationProvider extends ChangeNotifier {
  GoogleMapController? mapController;
  BitmapDescriptor? customMarkerIcon;
  LatLng currentLatLng = const LatLng(0.0, 0.0);
  bool isUsingCurrentLocation = true;
  Set<Marker> markers = {}; // Set of markers
  String fullAddress = "Fetching address...";
  String address = "";
  String area = "";
  String city = "";
  String country = "";
  String pinCode = "";
  String state = "";
  String latitude = "";
  String longitude = "";
  MapType currentMapType = MapType.normal;

  void toggleMapType() {
    currentMapType = currentMapType == MapType.normal
        ? MapType.satellite
        : MapType.normal;
    notifyListeners();
  }

  Future<void> zoomIn() async {
    try {
      await mapController?.animateCamera(CameraUpdate.zoomIn());
    } catch (_) {}
  }

  Future<void> zoomOut() async {
    try {
      await mapController?.animateCamera(CameraUpdate.zoomOut());
    } catch (_) {}
  }

  Future<BitmapDescriptor> getCustomMarker() async {
    final ByteData data = await rootBundle.load(
      'assets/images/locationpin.png',
    );
    final Uint8List bytes = data.buffer.asUint8List();

    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 40, // marker width
      targetHeight: 40, // marker height
    );

    final ui.FrameInfo fi = await codec.getNextFrame();
    final ByteData? resized = await fi.image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return BitmapDescriptor.bytes(resized!.buffer.asUint8List());
  }

  Future<void> loadCustomMarker() async {
    customMarkerIcon = await getCustomMarker();
    notifyListeners();
  } /* ==================== Fetch Current Location (Works for Android, iOS, and Web) ======================= */

  Future<void> fetchCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    /// 🔥 If denied → request first
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    /// 🔥 If permanently denied → open settings & re-check
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();

      /// ⏳ Wait small delay for user to return
      await Future.delayed(const Duration(seconds: 2));

      /// 🔥 Re-check permission after returning
      permission = await Geolocator.checkPermission();

      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return;
      }
    }

    /// 🔥 If permission granted → get location
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );

      currentLatLng = LatLng(position.latitude, position.longitude);
      latitude = position.latitude.toString();
      longitude = position.longitude.toString();
      notifyListeners();

      try {
        await mapController?.animateCamera(
          CameraUpdate.newLatLng(currentLatLng),
        );
      } catch (e) {
        printLog("animateCamera error: $e");
      }

      updateMarker(currentLatLng, "currentMarker");
      await updateAddress(currentLatLng);
    }
  }

  void onMapTapped(LatLng latLng) {
    currentLatLng = latLng;
    updateMarker(currentLatLng, "picmarker");
    updateAddress(latLng);
    notifyListeners();
  }

  void updateMarker(LatLng latLng, String markarId) {
    markers.clear();
    markers.add(
      Marker(
        markerId: MarkerId(markarId),
        position: latLng,
        draggable: true,
        icon:
            customMarkerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    );
    notifyListeners();
  }
  /* Using (LatLng) Adress Fetch */

  Future<void> updateAddress(LatLng latLng) async {
    try {
      final url =
          "https://maps.googleapis.com/maps/api/geocode/json?latlng=${latLng.latitude},${latLng.longitude}&key=${Constant.googleApikey}";

      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);

      if (data["status"] == "OK") {
        final result = data["results"][0];

        fullAddress = result["formatted_address"];

        for (var component in result["address_components"]) {
          List types = component["types"];

          if (types.contains("street_number")) {
            address = component["long_name"];
          }

          if (types.contains("route")) {
            address = "$address ${component["long_name"]}".trim();
          }

          // Main building / mall / place
          if (types.contains("premise") ||
              types.contains("point_of_interest") ||
              types.contains("establishment")) {
            if ((address).isEmpty) {
              address = component["long_name"];
            }
          }

          // Area
          if (types.contains("sublocality") ||
              types.contains("sublocality_level_1") ||
              types.contains("neighborhood")) {
            area = component["long_name"];
          }

          // City
          if (types.contains("locality") ||
              types.contains("administrative_area_level_2")) {
            city = component["long_name"];
          }

          // State
          if (types.contains("administrative_area_level_1")) {
            state = component["long_name"];
          }

          // Country
          if (types.contains("country")) {
            country = component["long_name"];
          }

          // Pincode
          if (types.contains("postal_code")) {
            pinCode = component["long_name"];
          }
        }

        /// 🔹 Fix long address issue using formatted_address
        String tempAddress = fullAddress;

        if ((country).isNotEmpty) {
          tempAddress = tempAddress.replaceAll(", $country", "");
        }

        if ((pinCode).isNotEmpty && (state).isNotEmpty) {
          tempAddress = tempAddress.replaceAll("$state $pinCode", "");
          tempAddress = tempAddress.replaceAll(", $state", "");
        }

        if ((city).isNotEmpty) {
          tempAddress = tempAddress.replaceAll(", $city", "");
        }

        if ((area).isNotEmpty) {
          tempAddress = tempAddress.replaceAll(", $area", "");
        }

        address = tempAddress.trim();

        printLog("Final Address: $address");

        printLog("Geocode error address: $address");

        latitude = latLng.latitude.toString();
        longitude = latLng.longitude.toString();

        notifyListeners();
      }
    } catch (e) {
      printLog("Geocode error: $e");
    }
  }

  /* Search Address And Move Marker */
  void _applySearchedAddress(String value) {
    final text = value.trim();
    if (text.isEmpty) return;

    final parts = text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    fullAddress = text;
    address = parts.isNotEmpty ? parts[0] : text;
    area = parts.length > 1 ? parts[1] : "";
    city = parts.length > 2 ? parts[2] : "";

    if (parts.length >= 4) {
      state = parts[parts.length - 2];
      country = parts.last;
    } else {
      state = parts.length > 3 ? parts[3] : "";
      country = "";
    }

    final pinMatch = RegExp(r'\b\d{5,6}\b').firstMatch(text);
    pinCode = pinMatch?.group(0) ?? "";
  }

  Future<void> onSearchPlaceSelected({
    required String description,
    double? lat,
    double? lng,
  }) async {
    _applySearchedAddress(description);
    notifyListeners();

    if (lat != null && lng != null) {
      final selectedLatLng = LatLng(lat, lng);
      currentLatLng = selectedLatLng;
      latitude = lat.toString();
      longitude = lng.toString();
      printLog("Search selected latitude: $lat");
      printLog("Search selected longitude: $lng");

      try {
        await mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(selectedLatLng, 15.0),
        );
      } catch (_) {}

      updateMarker(selectedLatLng, "searchMarker");
      return;
    }

    await onSearchTextChanged(description);
  }

  Future<void> onSearchTextChanged(String query) async {
    _applySearchedAddress(query);
    notifyListeners();
    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/geocode/json',
        <String, String>{
          'address': query,
          'key': Constant.googleApikey ?? '',
        },
      );
      final response = await http.get(uri);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        printLog('Address geocode failed: HTTP ${response.statusCode}');
        return;
      }

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic> || data['status'] != 'OK') {
        printLog("Address geocode failed: ${data is Map ? data['status'] : 'invalid response'}");
        return;
      }

      final results = data['results'];
      if (results is! List || results.isEmpty) return;
      final first = results.first;
      if (first is! Map) return;
      final geometry = first['geometry'];
      if (geometry is! Map) return;
      final location = geometry['location'];
      if (location is! Map) return;

      final lat = (location['lat'] as num?)?.toDouble();
      final lng = (location['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return;

      final selectedLatLng = LatLng(lat, lng);
      currentLatLng = selectedLatLng;
      latitude = lat.toString();
      longitude = lng.toString();
      printLog('Search geocode latitude: $lat');
      printLog('Search geocode longitude: $lng');

      try {
        await mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(selectedLatLng, 15.0),
        );
      } catch (_) {}

      updateMarker(selectedLatLng, 'searchMarker');
    } catch (e) {
      printLog('Address geocode error: $e');
    }
  }

  void clearProvider() {
    mapController?.dispose();
    customMarkerIcon;
    currentLatLng = const LatLng(0.0, 0.0);
    isUsingCurrentLocation = true;
    currentMapType = MapType.normal;
    markers = {}; // Set of markers
    fullAddress = "Fetching address..."; // Address to display
    address = "";
    pinCode = "";
    latitude = "";
    longitude = "";
    area = "";
    city = "";
    state = "";
    country = "";
  }
}
