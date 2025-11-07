import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/overpass_service.dart';
import '../utils/location_utils.dart';
import 'place_detail_screen.dart';

class PlaceRecommendationScreen extends StatefulWidget {
  const PlaceRecommendationScreen({super.key});

  @override
  State<PlaceRecommendationScreen> createState() =>
      _PlaceRecommendationScreenState();
}

class _PlaceRecommendationScreenState
    extends State<PlaceRecommendationScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _places = [];
  String? _error;
  Position? _userPosition;
  bool _isInJogja = false;
  String _searchQuery = '';
  String? _currentAddress;

  @override
  void initState() {
    super.initState();
    _initLocationAndData();
  }

  Future<void> _initLocationAndData() async {
    try {
      setState(() {
        _loading = true;
        _currentAddress = null;
      });

      // Request permission
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _error = 'Location service is disabled.';
          _loading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _error = 'Location permission denied.';
            _loading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _error =
              'Location permission permanently denied. Enable it in settings.';
          _loading = false;
        });
        return;
      }

      // ✅ Get current position
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _userPosition = pos;

      await _getAddressFromLatLon(pos.latitude, pos.longitude);

      // ✅ Deteksi apakah user di sekitar Yogyakarta (radius 60 km)
      const double jogjaLat = -7.797068;
      const double jogjaLon = 110.370529;
      final distanceToJogja = LocationUtils.distanceInKm(
          pos.latitude, pos.longitude, jogjaLat, jogjaLon);

      if (distanceToJogja > 60) {
        setState(() {
          _isInJogja = false;
          _loading = false;
        });
        return;
      }

      _isInJogja = true;

      
      final results = await OverpassService.fetchTouristPlaces();

      // Tambahkan jarak antar user dan lokasi wisata
      for (var p in results) {
        p['distance'] = LocationUtils.distanceInKm(
            pos.latitude, pos.longitude, p['lat'], p['lon']);
      }

      // Urutkan berdasarkan jarak
      results.sort(
          (a, b) => (a['distance'] ?? 9999).compareTo(b['distance'] ?? 9999));

      setState(() {
        _places = results;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
      });
    }
  }


  Future<void> _getAddressFromLatLon(double lat, double lon) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _currentAddress =
              "${place.street ?? ''}, ${place.locality ?? ''}, ${place.subAdministrativeArea ?? ''}, ${place.country ?? ''}";
        });
      } else {
        _currentAddress = "Address not found";
      }
    } catch (e) {
      setState(() {
        _currentAddress = "Failed to get address";
      });
    }
  }

  
  Future<void> _openInMaps(double lat, double lon, String name) async {
    final url =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon($name)');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  
  List<Map<String, dynamic>> get _filteredPlaces {
    return _places.where((p) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      return name.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tourist Attractions (Yogyakarta)"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(onPressed: _initLocationAndData, icon: const Icon(Icons.refresh))
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : !_isInJogja
                  ? const Center(
                      child: Text(
                        "This service is only available in Yogyakarta area.\nPlease enable location and try again.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : _places.isEmpty
                      ? const Center(child: Text("No tourist places found."))
                      : Column(
                          children: [
                            // 🔹 Header
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Explore Yogyakarta Tourist Attractions 🌏",
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    "Discover nearby museums, landmarks, and attractions based on your location.",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 14),
                                  ),
                                  const SizedBox(height: 10),

                                  // 🔹 Lokasi user saat ini
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.location_on,
                                          color: Colors.red, size: 22),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          _currentAddress ??
                                              "Detecting your location...",
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.refresh,
                                            color: Colors.green),
                                        onPressed: _initLocationAndData,
                                        tooltip: "Refresh Location",
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  // 🔹 Search bar
                                  TextField(
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.search),
                                      hintText: "Search tourist places...",
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onChanged: (val) =>
                                        setState(() => _searchQuery = val),
                                  ),
                                ],
                              ),
                            ),

                            // 🔹 List of places
                            Expanded(
                              child: ListView.builder(
                                itemCount: _filteredPlaces.length,
                                itemBuilder: (context, index) {
                                  final place = _filteredPlaces[index];
                                  final distance = place['distance'] != null
                                      ? "${place['distance'].toStringAsFixed(2)} km"
                                      : "Unknown";

                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    elevation: 5,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15)),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(15),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                PlaceDetailScreen(place: place),
                                          ),
                                        );
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                    top: Radius.circular(15)),
                                            child: (place['image'] != null &&
                                                    place['image']
                                                        .toString()
                                                        .isNotEmpty)
                                                ? Image.network(
                                                    place['image'],
                                                    height: 180,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Image.asset(
                                                    'assets/images/default_place.jpg',
                                                    height: 180,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  place['name'],
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "${place['type']} • $distance",
                                                  style: const TextStyle(
                                                      color: Colors.grey),
                                                ),
                                                const SizedBox(height: 8),
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: IconButton(
                                                    icon: const Icon(Icons.map,
                                                        color: Colors.green),
                                                    onPressed: () {
                                                      _openInMaps(
                                                          place['lat'],
                                                          place['lon'],
                                                          place['name']);
                                                    },
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
    );
  }
}
