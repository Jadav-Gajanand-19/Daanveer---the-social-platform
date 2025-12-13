// lib/screens/ngo/ngo_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/geolocator_provider.dart';
import '../../../providers/user_provider.dart';
import '../auth/login_screen.dart' show customPrimary;

class NgoSetupScreen extends ConsumerStatefulWidget {
  final String uid;
  const NgoSetupScreen({super.key, required this.uid});

  @override
  ConsumerState<NgoSetupScreen> createState() => _NgoSetupScreenState();
}

class _NgoSetupScreenState extends ConsumerState<NgoSetupScreen> {
  final _radiusController = TextEditingController(
    text: '10',
  ); // Default 10km radius
  final _nameController = TextEditingController(); // For initial NGO name setup

  double _currentLat = 0.0;
  double _currentLng = 0.0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  @override
  void dispose() {
    _radiusController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _fetchLocation() async {
    // Attempt to load the user's current location from the provider
    ref.read(userLocationProvider).whenData((position) {
      if (mounted) {
        setState(() {
          _currentLat = position.latitude;
          _currentLng = position.longitude;
        });
      }
    });
  }

  Future<void> _saveNgoDetails() async {
    if (_currentLat == 0.0 || _currentLng == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location not ready. Please wait.")),
      );
      return;
    }
    final radius = double.tryParse(_radiusController.text) ?? 10.0;

    setState(() {
      _isLoading = true;
    });

    try {
      final userService = ref.read(userServiceProvider);

      // Update Name/Details (we use update here, but a full registration screen would handle this)
      await userService.updateUserNgoDetails(widget.uid, _nameController.text);

      // Update Geo Details
      await userService.updateNgoGeoDetails(
        widget.uid,
        _currentLat,
        _currentLng,
        radius.toInt(),
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("NGO Setup Complete!")));
        // This will trigger AuthChecker -> NgoDashboard
        Navigator.of(context).pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Setup Failed: $e")));
    } finally {
      if (mounted)
        setState(() {
          _isLoading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show location status
    final locationAsync = ref.watch(userLocationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('NGO Setup'),
        backgroundColor: customPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Welcome NGO! We need your operational details for donor matching.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),

            // NGO Name Input
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'NGO/Organization Name',
                prefixIcon: const Icon(Icons.business, color: customPrimary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => v!.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 20),

            // Operational Radius Input
            TextFormField(
              controller: _radiusController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Operational Radius (in Km)',
                prefixIcon: const Icon(
                  Icons.location_searching,
                  color: customPrimary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Location Display
            const Text(
              'Headquarters Location:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            locationAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (err, stack) => Text(
                'Error: $err. Please enable GPS.',
                style: const TextStyle(color: Colors.red),
              ),
              data: (position) {
                _currentLat = position.latitude;
                _currentLng = position.longitude;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lat: ${_currentLat.toStringAsFixed(6)}, Lng: ${_currentLng.toStringAsFixed(6)}',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    Text(
                      'Status: Location Ready',
                      style: TextStyle(color: customPrimary),
                    ),
                    const SizedBox(height: 10),
                    // TODO: Add "Pick on Map" button here
                  ],
                );
              },
            ),
            const SizedBox(height: 40),

            // Submit Button
            ElevatedButton(
              onPressed: (_isLoading || _currentLat == 0.0)
                  ? null
                  : _saveNgoDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: customPrimary,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Save and Go to Dashboard',
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
