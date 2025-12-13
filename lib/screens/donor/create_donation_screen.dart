// lib/screens/donor/create_donation_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/services.dart'; // For input formatters
import 'dart:io'; // For the File type from image_picker
import '../../../providers/donation_provider.dart';
import '../../../providers/geolocator_provider.dart';
import '../../../providers/image_provider.dart';
import '../../../providers/user_provider.dart';
import '../auth/login_screen.dart' show customPrimary;

enum DonationCategory { food, clothes, books, medical, other }

class CreateDonationScreen extends ConsumerStatefulWidget {
  const CreateDonationScreen({super.key});

  @override
  ConsumerState<CreateDonationScreen> createState() =>
      _CreateDonationScreenState();
}

class _CreateDonationScreenState extends ConsumerState<CreateDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _addressController = TextEditingController(); // Populated by Geocoding

  DonationCategory _selectedCategory = DonationCategory.food;
  bool _requiresPickup = true;
  bool _isLoading = false;

  // State for Image Management
  final List<File> _selectedImages = []; // Stores local file paths

  // State to hold location data once fetched
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _fetchInitialLocation();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _quantityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // --- Location Handling ---
  void _fetchInitialLocation() async {
    final locationAsync = ref.read(userLocationProvider);

    locationAsync.whenData((position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
          // Placeholder Address: In a real app, this is filled via Geocoding API
          _addressController.text = "Location Ready: Tap to update address";
        });
      }
    });
  }

  // --- Image Handling ---
  void _pickImages() async {
    final imageService = ref.read(imageServiceProvider);

    // We allow only one image for simplicity in the hackathon, but logic can handle multiple
    final File? pickedFile = await imageService.pickImage();

    if (pickedFile != null && mounted) {
      setState(() {
        _selectedImages.add(pickedFile);
      });
      // For hackathon: Show snackbar confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Image added: ${_selectedImages.length} photo(s) selected.',
          ),
        ),
      );
    }
  }

  // --- Submission Logic ---
  Future<void> _submitDonation() async {
    if (!_formKey.currentState!.validate() || _currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields and wait for location.'),
        ),
      );
      return;
    }
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one photo of the donation.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userModel = ref.read(currentUserProvider).value;
      final role = userModel?['role']?.toString() ?? '';

      if (userModel == null || role != 'donor') {
        throw Exception('User role not authorized for donation creation.');
      }

      final userId = userModel['id']?.toString() ?? '';

      final imageService = ref.read(imageServiceProvider);

      // 1. UPLOAD IMAGES TO FIREBASE STORAGE
      final List<String> uploadedUrls = [];
      for (final imageFile in _selectedImages) {
        final url = await imageService.uploadDonationImage(imageFile, userId);
        uploadedUrls.add(url);
      }

      // 2. CREATE MAP DATA FOR SUPABASE
      final newDonation = {
        'donor_id': userId,
        'latitude': _currentPosition!.latitude,
        'longitude': _currentPosition!.longitude,
        'pickup_address': _addressController.text.trim(),
        'category': _selectedCategory
            .toString()
            .split('.')
            .last, // 'food', 'clothes' etc
        'description': _descriptionController.text.trim(),
        'quantity': int.parse(_quantityController.text.trim()),
        'image_urls': uploadedUrls,
        'requires_pickup': _requiresPickup,
        'status': 'pending', // Default status
        'created_at': DateTime.now().toIso8601String(),
      };

      // 3. SUBMIT TO SUPABASE
      final donationService = ref.read(donationServiceProvider);
      await donationService.createDonation(newDonation);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Donation Request Submitted! Matching with NGOs...'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- UI Build Method ---
  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(userLocationProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Create New Donation'),
        backgroundColor: customPrimary,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // --- 1. Category Selector ---
              const Text(
                'What are you donating?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              _buildCategoryChips(),
              const SizedBox(height: 25),

              // --- 2. Description ---
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: _buildInputDecoration(
                  labelText:
                      'Brief Description of items (e.g., 2 boxes of clothes, books for ages 5-10)',
                  icon: Icons.description,
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Description is required.'
                    : null,
              ),
              const SizedBox(height: 25),

              // --- 3. Quantity and Photos ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _buildInputDecoration(
                        labelText: 'Quantity/Count',
                        icon: Icons.numbers,
                      ),
                      validator: (value) =>
                          value == null || int.tryParse(value) == null
                          ? 'Valid quantity required.'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 15),
                  // Image Picker Button
                  _buildImagePickerButton(),
                ],
              ),

              // Display Selected Images
              if (_selectedImages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 15.0),
                  child: SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedImages.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  _selectedImages[index],
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: -5,
                                right: -5,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _selectedImages.removeAt(index);
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

              const SizedBox(height: 30),

              // --- 4. Location Status & Address ---
              const Text(
                'Pickup/Drop-off Location',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              locationAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (err, stack) => Text(
                  'Location Error: ${err.toString()}',
                  style: const TextStyle(color: Colors.red),
                ),
                data: (position) {
                  return Column(
                    children: [
                      TextFormField(
                        controller: _addressController,
                        // Allow manual editing or selection after Geocoding provides a start
                        decoration: _buildInputDecoration(
                          labelText: 'Pickup Address',
                          icon: Icons.location_on,
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.map, color: Colors.grey),
                            onPressed: () {
                              /* TODO: Implement Map Picker here */
                            },
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Location address is required.'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'GPS: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 30),

              // --- 5. Pickup Option ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Do you require a pickup?',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Switch(
                    value: _requiresPickup,
                    onChanged: (bool value) {
                      setState(() {
                        _requiresPickup = value;
                      });
                    },
                    activeColor: customPrimary,
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // --- 6. Submit Button ---
              ElevatedButton(
                onPressed: _isLoading ? null : _submitDonation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: customPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Submit Donation Request',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  InputDecoration _buildInputDecoration({
    required String labelText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      prefixIcon: Icon(icon, color: customPrimary),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: customPrimary, width: 2),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: DonationCategory.values.map((category) {
        final categoryName = category.toString().split('.').last;
        final isSelected = _selectedCategory == category;
        return FilterChip(
          label: Text(
            categoryName.substring(0, 1).toUpperCase() +
                categoryName.substring(1),
          ),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedCategory = category;
            });
          },
          selectedColor: customPrimary.withOpacity(0.8),
          checkmarkColor: Colors.white,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          backgroundColor: Colors.grey.shade100,
        );
      }).toList(),
    );
  }

  Widget _buildImagePickerButton() {
    return InkWell(
      onTap: _isLoading ? null : _pickImages,
      child: Container(
        width: 120,
        height: 56,
        decoration: BoxDecoration(
          color: customPrimary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: customPrimary.withOpacity(0.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_selectedImages.isEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, color: customPrimary, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    'Add Photos',
                    style: TextStyle(
                      color: customPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            if (_selectedImages.isNotEmpty)
              Text(
                '${_selectedImages.length} Photo(s) Added',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: customPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
