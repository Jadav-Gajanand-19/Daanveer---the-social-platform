import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/user_provider.dart';
import 'dart:async';

const String MAPTILER_KEY = String.fromEnvironment(
  'MAPTILER_KEY',
  defaultValue: 'JWs3mVFcKNPz5Ar0TSGd',
);

class NearbyNgosMapScreen extends ConsumerStatefulWidget {
  const NearbyNgosMapScreen({super.key});

  @override
  ConsumerState<NearbyNgosMapScreen> createState() =>
      _NearbyNgosMapScreenState();
}

class _NearbyNgosMapScreenState extends ConsumerState<NearbyNgosMapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  LatLng _initialCenter = const LatLng(28.6139, 77.2090);
  LatLng? _currentLocation;
  bool _isLoadingLocation = true;
  String? _locationError;
  String _searchQuery = '';

  final Color kPrimaryGreen = const Color(0xFF00A86B);

  // Real NGO data for showcase (around Delhi area)
  final List<Map<String, dynamic>> _dummyNgos = [
    {
      'name': 'SOS Children\'s Villages of India',
      'lat': 28.5355,
      'lng': 77.3910,
      'address': 'Sector 41, Faridabad, Haryana',
      'phone': '+91 129 2277015',
      'verified': true,
    },
    {
      'name': 'Salaam Baalak Trust',
      'lat': 28.6304,
      'lng': 77.2177,
      'address': 'Connaught Place, New Delhi',
      'phone': '+91 11 23584164',
      'verified': true,
    },
    {
      'name': 'Udayan Care',
      'lat': 28.5494,
      'lng': 77.2001,
      'address': 'Saket, New Delhi',
      'phone': '+91 11 26963550',
      'verified': true,
    },
    {
      'name': 'Palna',
      'lat': 28.6139,
      'lng': 77.2090,
      'address': 'Rajpur Road, Civil Lines, Delhi',
      'phone': '+91 11 23817989',
      'verified': true,
    },
    {
      'name': 'CRY - Child Rights and You',
      'lat': 28.5672,
      'lng': 77.2100,
      'address': 'Hauz Khas, New Delhi',
      'phone': '+91 11 29533451',
      'verified': true,
    },
    {
      'name': 'TOT Foundation',
      'lat': 28.7041,
      'lng': 77.1025,
      'address': 'Rohini Sector 7, Delhi',
      'phone': '+91 11 27555124',
      'verified': true,
    },
    {
      'name': 'Bal Raksha Bharat (Save the Children)',
      'lat': 28.5244,
      'lng': 77.2066,
      'address': 'Qutab Institutional Area, New Delhi',
      'phone': '+91 11 46574200',
      'verified': true,
    },
    {
      'name': 'Hope Project',
      'lat': 28.6692,
      'lng': 77.4538,
      'address': 'Indirapuram, Ghaziabad',
      'phone': '+91 120 4567890',
      'verified': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied.');
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _initialCenter = _currentLocation!;
        _isLoadingLocation = false;
      });

      _mapController.move(_initialCenter, 13);
    } catch (e) {
      if (mounted) {
        setState(() {
          _locationError = e.toString();
          _isLoadingLocation = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ngosAsyncValue = ref.watch(ngosStreamProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // MAP
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _initialCenter,
                initialZoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=$MAPTILER_KEY',
                  userAgentPackageName: 'com.daanveer.app',
                ),

                // Current Location
                if (_currentLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _currentLocation!,
                        width: 60,
                        height: 60,
                        child: _buildCurrentLocationMarker(),
                      ),
                    ],
                  ),

                // NGO Markers (Real + Dummy)
                ngosAsyncValue.when(
                  data: (realNgos) {
                    // Combine real NGOs with dummy data
                    final List<Marker> allMarkers = [];

                    // Add dummy NGOs
                    for (var dummyNgo in _dummyNgos) {
                      final name = dummyNgo['name'] as String;
                      // Apply search filter
                      if (_searchQuery.isNotEmpty &&
                          !name.toLowerCase().contains(_searchQuery)) {
                        continue;
                      }

                      allMarkers.add(
                        Marker(
                          point: LatLng(
                            dummyNgo['lat'] as double,
                            dummyNgo['lng'] as double,
                          ),
                          width: 50,
                          height: 50,
                          child: GestureDetector(
                            onTap: () => _showDummyNgoDetails(dummyNgo),
                            child: _buildNgoMarker(),
                          ),
                        ),
                      );
                    }

                    // Add real NGOs from Supabase
                    for (var ngo in realNgos) {
                      final lat = (ngo['latitude'] as num?)?.toDouble() ?? 0.0;
                      final lng = (ngo['longitude'] as num?)?.toDouble() ?? 0.0;

                      if (lat == 0.0 && lng == 0.0) continue;

                      // Apply search filter
                      final name = ngo['ngo_name']?.toString() ?? '';
                      if (_searchQuery.isNotEmpty &&
                          !name.toLowerCase().contains(_searchQuery)) {
                        continue;
                      }

                      allMarkers.add(
                        Marker(
                          point: LatLng(lat, lng),
                          width: 50,
                          height: 50,
                          child: GestureDetector(
                            onTap: () => _showNgoDetails(ngo),
                            child: _buildNgoMarker(),
                          ),
                        ),
                      );
                    }

                    return MarkerLayer(markers: allMarkers);
                  },
                  loading: () {
                    // Show dummy NGOs even while loading real data
                    final List<Marker> dummyMarkers = [];
                    for (var dummyNgo in _dummyNgos) {
                      final name = dummyNgo['name'] as String;
                      if (_searchQuery.isNotEmpty &&
                          !name.toLowerCase().contains(_searchQuery)) {
                        continue;
                      }

                      dummyMarkers.add(
                        Marker(
                          point: LatLng(
                            dummyNgo['lat'] as double,
                            dummyNgo['lng'] as double,
                          ),
                          width: 50,
                          height: 50,
                          child: GestureDetector(
                            onTap: () => _showDummyNgoDetails(dummyNgo),
                            child: _buildNgoMarker(),
                          ),
                        ),
                      );
                    }
                    return MarkerLayer(markers: dummyMarkers);
                  },
                  error: (e, s) {
                    // Show dummy NGOs on error
                    final List<Marker> dummyMarkers = [];
                    for (var dummyNgo in _dummyNgos) {
                      dummyMarkers.add(
                        Marker(
                          point: LatLng(
                            dummyNgo['lat'] as double,
                            dummyNgo['lng'] as double,
                          ),
                          width: 50,
                          height: 50,
                          child: GestureDetector(
                            onTap: () => _showDummyNgoDetails(dummyNgo),
                            child: _buildNgoMarker(),
                          ),
                        ),
                      );
                    }
                    return MarkerLayer(markers: dummyMarkers);
                  },
                ),
              ],
            ),

            // SEARCH BAR WITH SUGGESTIONS
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey.shade600),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search NGOs or Orphanages',
                              hintStyle: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                            ),
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value.toLowerCase();
                              });
                            },
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: Colors.grey.shade600,
                              size: 20,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                  ),

                  // SUGGESTIONS DROPDOWN
                  if (_searchQuery.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ngosAsyncValue.when(
                        data: (realNgos) {
                          // Combine and filter suggestions
                          final List<Map<String, dynamic>> suggestions = [];

                          // Add matching dummy NGOs
                          for (var dummyNgo in _dummyNgos) {
                            final name = dummyNgo['name'] as String;
                            if (name.toLowerCase().contains(_searchQuery)) {
                              suggestions.add({
                                'name': name,
                                'address': dummyNgo['address'],
                                'isDummy': true,
                                'data': dummyNgo,
                              });
                            }
                          }

                          // Add matching real NGOs
                          for (var ngo in realNgos) {
                            final name = ngo['ngo_name']?.toString() ?? '';
                            final lat = (ngo['latitude'] as num?)?.toDouble();
                            final lng = (ngo['longitude'] as num?)?.toDouble();
                            if (name.toLowerCase().contains(_searchQuery) &&
                                lat != null &&
                                lng != null) {
                              suggestions.add({
                                'name': name,
                                'address':
                                    ngo['address']?.toString() ?? 'No address',
                                'isDummy': false,
                                'data': ngo,
                              });
                            }
                          }

                          if (suggestions.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'No results found',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            );
                          }

                          return ListView.builder(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: suggestions.length,
                            itemBuilder: (context, index) {
                              final suggestion = suggestions[index];
                              return ListTile(
                                leading: Icon(
                                  Icons.location_on,
                                  color: kPrimaryGreen,
                                  size: 20,
                                ),
                                title: Text(
                                  suggestion['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  suggestion['address'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () {
                                  // Move map to this location and show details
                                  if (suggestion['isDummy']) {
                                    final dummyNgo =
                                        suggestion['data']
                                            as Map<String, dynamic>;
                                    final lat = dummyNgo['lat'] as double;
                                    final lng = dummyNgo['lng'] as double;
                                    _mapController.move(LatLng(lat, lng), 15);
                                    _showDummyNgoDetails(dummyNgo);
                                  } else {
                                    final ngo =
                                        suggestion['data']
                                            as Map<String, dynamic>;
                                    final lat =
                                        (ngo['latitude'] as num?)?.toDouble() ??
                                        0.0;
                                    final lng =
                                        (ngo['longitude'] as num?)
                                            ?.toDouble() ??
                                        0.0;
                                    _mapController.move(LatLng(lat, lng), 15);
                                    _showNgoDetails(ngo);
                                  }

                                  // Clear search
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              );
                            },
                          );
                        },
                        loading: () => const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (e, s) => Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Error loading suggestions',
                            style: TextStyle(color: Colors.red.shade600),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // LEGEND
            Positioned(
              left: 16,
              bottom: 120,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: Color(0xFF00A86B),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'NGO',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'You',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // LOADING
            if (_isLoadingLocation)
              Container(
                color: Colors.black12,
                child: const Center(child: CircularProgressIndicator()),
              ),

            // ERROR
            if (_locationError != null)
              Positioned(
                top: 90,
                left: 20,
                right: 20,
                child: Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          "Location Error: $_locationError",
                          style: const TextStyle(color: Colors.red),
                        ),
                        TextButton(
                          onPressed: _determinePosition,
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),

      // RECENTER BUTTON
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        onPressed: () {
          if (_currentLocation != null) {
            _mapController.move(_currentLocation!, 13);
          } else {
            _determinePosition();
          }
        },
        child: Icon(Icons.my_location, color: kPrimaryGreen),
      ),
    );
  }

  Widget _buildCurrentLocationMarker() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.blue, width: 2),
      ),
      child: const Center(
        child: Icon(Icons.circle, color: Colors.blue, size: 15),
      ),
    );
  }

  Widget _buildNgoMarker() {
    return const Icon(Icons.location_on, color: Color(0xFF00A86B), size: 45);
  }

  void _showNgoDetails(Map<String, dynamic> ngo) {
    final lat = (ngo['latitude'] as num?)?.toDouble();
    final lng = (ngo['longitude'] as num?)?.toDouble();
    final ngoName = ngo['ngo_name']?.toString() ?? 'Unknown NGO';
    final address = ngo['address']?.toString() ?? 'No address available';
    final phone = ngo['phone']?.toString() ?? '';
    final isVerified = ngo['is_verified'] as bool? ?? false;

    String distanceStr = "Unknown";
    if (_currentLocation != null && lat != null && lng != null) {
      final Distance distance = const Distance();
      final double meters = distance.as(
        LengthUnit.Meter,
        _currentLocation!,
        LatLng(lat, lng),
      );
      if (meters > 1000) {
        distanceStr = "${(meters / 1000).toStringAsFixed(1)} km";
      } else {
        distanceStr = "${meters.toStringAsFixed(0)} m";
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Header with icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kPrimaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.volunteer_activism,
                      color: kPrimaryGreen,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ngoName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (isVerified)
                              Row(
                                children: const [
                                  Icon(
                                    Icons.verified,
                                    color: Color(0xFF00A86B),
                                    size: 16,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified',
                                    style: TextStyle(
                                      color: Color(0xFF00A86B),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            if (isVerified) const SizedBox(width: 12),
                            const Text(
                              '4.8',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '(124)',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 24),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Info Cards
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      Icons.location_on_outlined,
                      'Distance',
                      distanceStr,
                      kPrimaryGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      Icons.phone_outlined,
                      'Contact',
                      'Available',
                      Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Address section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.map_outlined,
                      color: Colors.grey.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Address',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            address,
                            style: const TextStyle(fontSize: 14, height: 1.4),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (phone.isNotEmpty) {
                          final Uri launchUri = Uri(scheme: 'tel', path: phone);
                          launchUrl(launchUri);
                        }
                      },
                      icon: const Icon(Icons.call, size: 20),
                      label: const Text(
                        "Call Now",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (lat != null && lng != null) {
                          final Uri mapUri = Uri.parse(
                            'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
                          );
                          launchUrl(
                            mapUri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      icon: const Icon(Icons.navigation, size: 20),
                      label: const Text(
                        "Navigate",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kPrimaryGreen,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        side: BorderSide(color: kPrimaryGreen, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade900,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showDummyNgoDetails(Map<String, dynamic> dummyNgo) {
    String distanceStr = "Unknown";
    if (_currentLocation != null) {
      final Distance distance = const Distance();
      final double meters = distance.as(
        LengthUnit.Meter,
        _currentLocation!,
        LatLng(dummyNgo['lat'] as double, dummyNgo['lng'] as double),
      );
      if (meters > 1000) {
        distanceStr = "${(meters / 1000).toStringAsFixed(1)} km";
      } else {
        distanceStr = "${meters.toStringAsFixed(0)} m";
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      dummyNgo['name'] as String,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Distance and Address
              Row(
                children: [
                  const Icon(Icons.location_on, size: 18, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      "$distanceStr away • ${dummyNgo['address']}",
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Verified Badge and Rating
              Row(
                children: [
                  if (dummyNgo['verified'] as bool)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00A86B).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.verified,
                            color: Color(0xFF00A86B),
                            size: 16,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Verified NGO',
                            style: TextStyle(
                              color: Color(0xFF00A86B),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 12),
                  Row(
                    children: const [
                      Text(
                        '4.8',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.star, color: Colors.amber, size: 16),
                      SizedBox(width: 4),
                      Text(
                        '(124)',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final Uri launchUri = Uri(
                          scheme: 'tel',
                          path: dummyNgo['phone'] as String,
                        );
                        launchUrl(launchUri);
                      },
                      icon: const Icon(
                        Icons.call,
                        size: 20,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "Call NGO",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final Uri mapUri = Uri.parse(
                          'https://www.google.com/maps/dir/?api=1&destination=${dummyNgo['lat']},${dummyNgo['lng']}',
                        );
                        launchUrl(mapUri, mode: LaunchMode.externalApplication);
                      },
                      icon: const Icon(Icons.navigation, size: 20),
                      label: const Text(
                        "Navigate",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
