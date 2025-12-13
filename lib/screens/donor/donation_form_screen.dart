import 'package:flutter/material.dart';
import 'select_ngo_screen.dart';

// Helper Colors
const kPrimaryGreen = Color(0xFF63C69C);
const kDarkGreen = Color(0xFF2E7D32);
const kBgColor = Color(0xFFF9FAFB);

class DonationFormScreen extends StatefulWidget {
  final String categoryName;

  const DonationFormScreen({super.key, required this.categoryName});

  @override
  State<DonationFormScreen> createState() => _DonationFormScreenState();
}

class _DonationFormScreenState extends State<DonationFormScreen> {
  // Category Configuration
  late List<String> _validUnits;
  late bool _showExpiry;
  late String _hintText;

  final List<Map<String, dynamic>> _items = [];

  final TextEditingController _notesController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initCategoryConfig();
    _addNewItem(); // Add initial item
  }

  void _initCategoryConfig() {
    final cat = widget.categoryName.toLowerCase();
    if (cat.contains('food')) {
      _validUnits = ['kg', 'liters', 'packets', 'boxes', 'plates'];
      _showExpiry = true;
      _hintText = "e.g., Rice, Bread, Canned Beans";
    } else if (cat.contains('cloth')) {
      _validUnits = ['pieces', 'sets', 'bags', 'pairs'];
      _showExpiry = false;
      _hintText = "e.g., Shirt, Jeans, Jacket";
    } else if (cat.contains('book')) {
      _validUnits = ['pieces', 'sets', 'boxes', 'bundles'];
      _showExpiry = false;
      _hintText = "e.g., Textbooks, Novels, Notebooks";
    } else if (cat.contains('furniture')) {
      _validUnits = ['pieces', 'sets'];
      _showExpiry = false;
      _hintText = "e.g., Chair, Table, Sofa";
    } else if (cat.contains('electronic') || cat.contains('toy')) {
      _validUnits = ['pieces', 'sets', 'boxes'];
      _showExpiry = false;
      _hintText = "e.g., Laptop, Doll, Board Game";
    } else {
      _validUnits = ['pieces', 'kg', 'sets', 'boxes'];
      _showExpiry = false;
      _hintText = "e.g., Item Name";
    }
  }

  @override
  void dispose() {
    for (var item in _items) {
      item['name'].dispose();
      item['quantity'].dispose();
      item['expiry'].dispose();
    }
    _notesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addNewItem() {
    setState(() {
      _items.add({
        'name': TextEditingController(),
        'quantity': TextEditingController(),
        'unit': _validUnits.first, // Use category default
        'expiry': TextEditingController(),
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items[index]['name'].dispose();
        _items[index]['quantity'].dispose();
        _items[index]['expiry'].dispose();
        _items.removeAt(index);
      });
    }
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: kPrimaryGreen,
            colorScheme: const ColorScheme.light(primary: kPrimaryGreen),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      String formattedDate =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      controller.text = formattedDate;
    }
  }

  void _submitForm() {
    bool isValid = true;
    for (var item in _items) {
      if (item['name'].text.isEmpty || item['quantity'].text.isEmpty) {
        isValid = false;
        break;
      }
    }

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in Item Name and Quantity for all items.'),
        ),
      );
      return;
    }

    // Prepare Data
    final donationData = {
      'category': widget.categoryName,
      'items': _items
          .map(
            (e) => {
              'name': e['name'].text,
              'quantity': e['quantity'].text,
              'unit': e['unit'],
              'expiry': e['expiry'].text,
            },
          )
          .toList(),
      'notes': _notesController.text,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SelectNgoScreen(donationData: donationData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Donate ${widget.categoryName} Items',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: child!,
            ),
          );
        },
        child: SafeArea(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 10.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Please list the items you wish to donate along with their quantities. Accurate details help NGOs plan better.",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: _items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 20),
                  itemBuilder: (context, index) {
                    return _buildItemForm(index);
                  },
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _addNewItem,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: kPrimaryGreen,
                        style: BorderStyle.solid,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: const Color(0xFFE8F5E9).withOpacity(0.3),
                    ),
                    icon: const Icon(Icons.add_circle, color: kPrimaryGreen),
                    label: const Text(
                      "Add Another Item",
                      style: TextStyle(
                        color: kPrimaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  "ADDITIONAL NOTES",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        "Any specific details or instructions for the NGO? (Optional)",
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: kPrimaryGreen),
                    ),
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 4,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Proceed to Donation Summary",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemForm(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)), // Staggered Effect
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        // ... rest of the child content
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "ITEM ${index + 1}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                if (_items.length > 1)
                  InkWell(
                    onTap: () => _removeItem(index),
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
            // ...
            const SizedBox(height: 12),
            const Text(
              "ITEM NAME",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _items[index]['name'],
              decoration: InputDecoration(
                hintText: _hintText,
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: kPrimaryGreen),
                ),
              ),
            ),
            // ... (rest of form)
            const SizedBox(height: 16),
            Row(
              // ... Row content
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "QUANTITY",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _items[index]['quantity'],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "0",
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: kPrimaryGreen),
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
                      const Text(
                        "UNIT",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _validUnits.contains(_items[index]['unit'])
                                ? _items[index]['unit']
                                : _validUnits[0],
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: kPrimaryGreen,
                            ),
                            items: _validUnits.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              setState(() {
                                _items[index]['unit'] = newValue!;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_showExpiry) ...[
              const SizedBox(height: 16),
              const Text(
                "EXPIRY DATE (OPTIONAL)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _selectDate(_items[index]['expiry']),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: _items[index]['expiry'],
                    decoration: InputDecoration(
                      hintText: "DD/MM/YYYY",
                      suffixIcon: const Icon(
                        Icons.calendar_today,
                        color: kPrimaryGreen,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: kPrimaryGreen),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
