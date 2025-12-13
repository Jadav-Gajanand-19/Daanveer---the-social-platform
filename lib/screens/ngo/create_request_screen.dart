import 'package:flutter/material.dart'; // v2 force update
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/donation_provider.dart';

class CreateRequestScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>?
  postToEdit; // Optional: If provided, we are in Edit Mode

  const CreateRequestScreen({super.key, this.postToEdit});

  @override
  ConsumerState<CreateRequestScreen> createState() =>
      _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  int _selectedTab = 0; // 0: Request, 1: Update, 2: Story
  String _selectedUrgency = 'Low'; // Low, Medium, High Priority

  // Controllers for Request Tab
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _quantityController;
  late final TextEditingController _instructionsController;
  String _selectedUnit = 'Kg';

  // Image Picker
  final ImagePicker _picker = ImagePicker();
  List<XFile> _imageFiles = [];
  // Hold existing image URL if editing
  List<String> _existingImageUrls = [];

  // Loading State
  bool _isPublishing = false;

  // Controllers for Update Tab
  late final TextEditingController _updateTitleController;
  late final TextEditingController _updateContentController;

  // Controllers for Story Tab
  late final TextEditingController _storyTitleController;
  late final TextEditingController _storyContentController;
  late final TextEditingController _storyCaptionController;

  // Colors
  static const primaryColor = Color(0xFF00A86B);
  static const textMain = Color(0xFF111A22);
  static const textSub = Color(0xFF57636C);
  static const borderColor = Color(0xFFE0E0E0);
  static const redColor = Color(0xFFE53935);

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final post = widget.postToEdit;

    // Default values
    var title = '';
    var content = '';
    var quantity = '';
    var instructions = '';
    var mediaCaption = '';
    var urgency = 'Low';
    var unit = 'Kg';

    if (post != null) {
      // Determine tab based on type
      final type = post['type'] ?? 'request';
      if (type == 'request')
        _selectedTab = 0;
      else if (type == 'update')
        _selectedTab = 1;
      else if (type == 'story')
        _selectedTab = 2;

      title = post['title'] ?? '';
      content = post['content'] ?? '';
      quantity = (post['target_quantity'] ?? '').toString();
      if (quantity == '0') quantity = '';
      instructions = post['dropoff_instructions'] ?? '';
      mediaCaption = post['media_caption'] ?? '';
      urgency = post['urgency'] ?? 'Low';
      unit = post['unit'] ?? 'Kg';

      final images = post['images'] as List?;
      if (images != null) {
        _existingImageUrls = List<String>.from(images);
      }
    }

    // Request
    _titleController = TextEditingController(text: title);
    _descriptionController = TextEditingController(text: content);
    _quantityController = TextEditingController(text: quantity);
    _instructionsController = TextEditingController(text: instructions);
    _selectedUrgency = urgency;
    _selectedUnit = unit;

    // Update
    _updateTitleController = TextEditingController(text: title);
    _updateContentController = TextEditingController(text: content);

    // Story
    _storyTitleController = TextEditingController(text: title);
    _storyContentController = TextEditingController(text: content);
    _storyCaptionController = TextEditingController(text: mediaCaption);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _instructionsController.dispose();

    _updateTitleController.dispose();
    _updateContentController.dispose();

    _storyTitleController.dispose();
    _storyContentController.dispose();
    _storyCaptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _imageFiles.addAll(images);
          // Limit to 5
          if (_imageFiles.length > 5) {
            _imageFiles = _imageFiles.sublist(0, 5);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Max 5 photos allowed')),
            );
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    }
  }

  String get _appBarTitle {
    if (_selectedTab == 1) return 'Create New Update';
    if (_selectedTab == 2) return 'Create New Story';
    return 'New Request';
  }

  String get _buttonText {
    if (_selectedTab == 1) return 'Publish Update';
    if (_selectedTab == 2) return 'Publish Story';
    return 'Publish Request';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _appBarTitle,
          style: const TextStyle(
            color: textMain,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => _publish(ref),
              child: const Text(
                'Post',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Tabs
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildTab('Request', 0),
                        _buildTab('Update', 1),
                        _buildTab('Story', 2),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Content based on tab
                  if (_selectedTab == 0) _buildRequestForm(),
                  if (_selectedTab == 1) _buildUpdateForm(),
                  if (_selectedTab == 2) _buildStoryForm(),

                  const SizedBox(height: 40), // Bottom spacer
                ],
              ),
            ),
          ),

          // 7. Bottom Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: Consumer(
                builder: (context, ref, _) {
                  return ElevatedButton(
                    onPressed: _isPublishing
                        ? null
                        : () {
                            _publish(ref);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 0,
                    ),
                    child: _isPublishing
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _buttonText,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        const Text(
          'Title',
          style: TextStyle(
            color: textMain,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: 'E.g., Winter Blankets for Shelter',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Description
        const Text(
          'Description',
          style: TextStyle(
            color: textMain,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descriptionController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText:
                'Describe your needs, the situation, or the story behind this request...',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 24),

        // Request Details Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.list_alt,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'REQUEST DETAILS',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Urgency Level
              Text(
                'URGENCY LEVEL',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildUrgencyChip('Low'),
                  const SizedBox(width: 10),
                  _buildUrgencyChip('Medium'),
                  const SizedBox(width: 10),
                  _buildUrgencyChip('High Priority'),
                ],
              ),
              const SizedBox(height: 20),

              // Quantity & Unit
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Target Quantity',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: 'e.g. 50',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: borderColor),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unit',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedUnit,
                              isExpanded: true,
                              items: ['Items', 'Kg', 'L', 'Sets']
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedUnit = v);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        _buildAttachmentsSection(),
        const SizedBox(height: 24),

        // Drop-off Instructions
        Row(
          children: [
            const Text(
              'Drop-off Instructions',
              style: TextStyle(
                color: textMain,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '(Optional)',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _instructionsController,
          decoration: InputDecoration(
            hintText: 'e.g. Main Gate, ask for Mr. Sharma',
            hintStyle: TextStyle(color: Colors.grey[400]),
            prefixIcon: Icon(
              Icons.location_on_outlined,
              color: Colors.grey[500],
              size: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        const Text(
          'Title',
          style: TextStyle(
            color: textMain,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _updateTitleController,
          decoration: InputDecoration(
            hintText: 'Title of your update',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Content
        const Text(
          'Content',
          style: TextStyle(
            color: textMain,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _updateContentController,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: 'Share your news or progress here...',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 24),

        _buildAttachmentsSection(),
      ],
    );
  }

  Widget _buildStoryForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        const Text(
          'Title',
          style: TextStyle(
            color: textMain,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _storyTitleController,
          decoration: InputDecoration(
            hintText: 'Optional: Story Title',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Story Content
        const Text(
          'Your Story',
          style: TextStyle(
            color: textMain,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _storyContentController,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: 'Tell your inspiring story here...',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 24),

        // Story Media Section
        const Text(
          'Story Media',
          style: TextStyle(
            color: textMain,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: _imageFiles.isNotEmpty || _existingImageUrls.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _imageFiles.isNotEmpty
                      ? (kIsWeb
                            ? Image.network(
                                _imageFiles.first.path,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(_imageFiles.first.path),
                                fit: BoxFit.cover,
                              ))
                      : Image.network(
                          _existingImageUrls.first,
                          fit: BoxFit.cover,
                        ),
                )
              : Center(
                  child: Icon(
                    Icons.image_outlined,
                    size: 40,
                    color: Colors.grey.shade400,
                  ),
                ),
        ),
        const SizedBox(height: 16),

        // Media Caption
        Text(
          'MEDIA CAPTION',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _storyCaptionController,
          decoration: InputDecoration(
            hintText: 'Briefly describe this moment...',
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentsSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Attachments',
              style: TextStyle(
                color: textMain,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            Text(
              'Max 5 photos',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: primaryColor.withOpacity(0.3),
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.add_a_photo_outlined,
                        color: primaryColor,
                        size: 28,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Add Photo',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // New Images
              ..._imageFiles.map(
                (file) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildImageItem(file: file),
                ),
              ),
              // Existing Images (Edit Mode)
              ..._existingImageUrls.map(
                (url) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildImageItem(url: url),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageItem({XFile? file, String? url}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: file != null
                ? (kIsWeb
                      ? Image.network(file.path, fit: BoxFit.cover)
                      : Image.file(File(file.path), fit: BoxFit.cover))
                : Image.network(url!, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () {
              setState(() {
                if (file != null) {
                  _imageFiles.remove(file);
                } else {
                  _existingImageUrls.remove(url);
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFF616161),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 12),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _publish(WidgetRef ref) async {
    if (_isPublishing) return;
    setState(() => _isPublishing = true);

    final user = ref.read(currentUserProvider).value;
    if (user == null) {
      setState(() => _isPublishing = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Error: User not found')));
      }
      return;
    }

    final ngoId = user['id'];
    Map<String, dynamic> requestData = {'ngo_id': ngoId};

    // Determine Type and Data
    if (_selectedTab == 0) {
      if (_titleController.text.isEmpty ||
          _descriptionController.text.isEmpty) {
        setState(() => _isPublishing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in Title and Description')),
        );
        return;
      }
      requestData['type'] = 'request';
      requestData['title'] = _titleController.text;
      requestData['content'] = _descriptionController.text;
      requestData['urgency'] = _selectedUrgency;
      requestData['target_quantity'] =
          int.tryParse(_quantityController.text) ?? 0;
      requestData['unit'] = _selectedUnit;
      requestData['dropoff_instructions'] = _instructionsController.text;
    } else if (_selectedTab == 1) {
      if (_updateTitleController.text.isEmpty ||
          _updateContentController.text.isEmpty) {
        setState(() => _isPublishing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in Title and Content')),
        );
        return;
      }
      requestData['type'] = 'update';
      requestData['title'] = _updateTitleController.text;
      requestData['content'] = _updateContentController.text;
    } else if (_selectedTab == 2) {
      // Story
      requestData['type'] = 'story';
      requestData['title'] = _storyTitleController.text;
      requestData['content'] = _storyContentController.text;
      requestData['media_caption'] = _storyCaptionController.text;
    }

    // Upload Images
    List<String> imageUrls = [..._existingImageUrls]; // Start with existing
    final supabase = Supabase.instance.client;

    try {
      for (var file in _imageFiles) {
        final bytes = await file.readAsBytes();
        final fileExt = file.name.split('.').last;
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${file.name.hashCode}.$fileExt';
        final filePath = '$ngoId/$fileName';

        await supabase.storage
            .from('ngo_requests')
            .uploadBinary(
              filePath,
              bytes,
              fileOptions: FileOptions(contentType: 'image/$fileExt'),
            );

        final imageUrl = supabase.storage
            .from('ngo_requests')
            .getPublicUrl(filePath);
        imageUrls.add(imageUrl);
      }

      requestData['images'] = imageUrls;

      if (widget.postToEdit != null) {
        // Update
        await ref
            .read(donationServiceProvider)
            .updateNgoRequest(widget.postToEdit!['id'], requestData);
      } else {
        // Create
        await ref.read(donationServiceProvider).createNgoRequest(requestData);
      }

      if (mounted) {
        final action = widget.postToEdit != null ? 'Updated' : 'Published';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Successfully $action!')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isPublishing = false);
      }
    }
  }

  // --- Helper Widgets ---

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? primaryColor : textSub,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUrgencyChip(String label) {
    final isHighPriority = label == 'High Priority';
    final isSelected = _selectedUrgency == label;

    Color bgColor = Colors.transparent;
    Color textColor = textSub;
    Color effBorderColor = borderColor;

    if (isSelected) {
      if (isHighPriority) {
        bgColor = const Color(0xFFFFEBEE);
        textColor = redColor;
        effBorderColor = redColor.withOpacity(0.3);
      } else {
        // Normal selection
        bgColor = Colors.white;
        textColor = textMain;
        effBorderColor = textMain; // or primaryColor
      }
    } else if (isHighPriority) {
      // Not selected high priority
      textColor = redColor;
      effBorderColor = redColor.withOpacity(0.3);
      bgColor = const Color(0xFFFFEBEE).withOpacity(0.5);
    }

    return InkWell(
      onTap: () => setState(() => _selectedUrgency = label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(
            color: isSelected && !isHighPriority ? textMain : effBorderColor,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: isSelected || isHighPriority
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// Custom widget for dashed border since standard flutter doesn't have one easily accessbile without package
class DottedBorderPlaceholder extends StatelessWidget {
  final Widget child;
  const DottedBorderPlaceholder({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // For now, using a simple container, but could be replaced with CustomPaint for real dashes
    // Using a light dashed style visually
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00A86B).withOpacity(0.3),
          width: 1,
          style: BorderStyle
              .none, // Using solid for simplicity in prototype, real dash needs CustomPaint
        ),
      ),
      // To simulate dash, we can just use the provided solid light border or add a package.
      // Keeping it simple as requested without adding external dependencies if possible.
      // Actually, let's just make it a solid light green border as it looks clean.
      child: child,
    );
  }
}
