import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';

// Helper Colors (Should be centralized but defining for speed)
const kPrimaryGreen = Color(0xFF63C69C);
const kBgColor = Color(0xFFF9FAFB);

class FindNgosScreen extends ConsumerStatefulWidget {
  const FindNgosScreen({super.key});

  @override
  ConsumerState<FindNgosScreen> createState() => _FindNgosScreenState();
}

class _FindNgosScreenState extends ConsumerState<FindNgosScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedCategory = "All"; // "All", "Food Banks", "Orphanages", "Education"

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ngosAsync = ref.watch(userServiceProvider).getNgosStream(); // Note: Ideally wrap in a provider, but direct call is okay for simple case

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Find NGOs", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // --- Search & Filter Section ---
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: "Search NGOs or Orphanages",
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                          filled: true,
                          fillColor: kBgColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kBgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: const Icon(Icons.tune, color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildChip("All"),
                      _buildChip("Food Banks"),
                      _buildChip("Orphanages"),
                      _buildChip("Education"),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- List Section ---
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: ngosAsync,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: kPrimaryGreen));
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                
                final allNgos = snapshot.data ?? [];
                
                // Filter Logic
                final filteredNgos = allNgos.where((ngo) {
                  final nameMatches = (ngo.ngoName ?? ngo.name).toLowerCase().contains(_searchQuery.toLowerCase());
                  // Mock Category matching since UserModel doesn't have explicit category field yet
                  // We can infer from name or description if available, or just ignore for now.
                  // For Hackathon, let's assume 'All' shows everything, and others filter by mock logic or name.
                  bool categoryMatches = true;
                  if (_selectedCategory != "All") {
                     // Simple heuristic: if name contains category keyword
                     // categoryMatches = (ngo.ngoName ?? "").toLowerCase().contains(_selectedCategory.toLowerCase()); 
                     // Or just show all since we don't have categories in DB yet.
                     categoryMatches = true; 
                  }
                  return nameMatches && categoryMatches;
                }).toList();

                if (filteredNgos.isEmpty) {
                   return Center(
                     child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
                         const SizedBox(height: 10),
                         const Text("No NGOs found", style: TextStyle(color: Colors.grey)),
                       ],
                     ),
                   );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredNgos.length + 1, // +1 for Footer
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    if (index == filteredNgos.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        child: Center(
                          child: Column(
                            children: [
                              const Text("No more results to show.", style: TextStyle(color: Colors.grey, fontSize: 12)),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {}, 
                                child: const Text("View all categories", style: TextStyle(color: kPrimaryGreen)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    
                    final ngo = filteredNgos[index];
                    return _buildNgoCard(ngo);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    bool isSelected = _selectedCategory == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? kPrimaryGreen : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildNgoCard(UserModel ngo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                  image: ngo.profileImageUrl != null 
                    ? DecorationImage(image: NetworkImage(ngo.profileImageUrl!), fit: BoxFit.cover)
                    : null,
                ),
                child: ngo.profileImageUrl == null 
                  ? const Icon(Icons.apartment, color: Colors.grey) 
                  : null,
              ),
              const SizedBox(width: 12),
              
              // Name & Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            ngo.ngoName ?? ngo.name, 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (ngo.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "VERIFIED",
                              style: TextStyle(color: kPrimaryGreen, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: kPrimaryGreen),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            "${ngo.address ?? 'Unknown Location'} • 1.2 km away", // Mock distance
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          Text(
            "Dedicated to helping the community through various initiatives...", // Description placeholder if mission is missing
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.5),
          ),
          
          const SizedBox(height: 12),
          const Divider(thickness: 0.5),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                   // Navigate to NGO Profile
                },
                child: const Row(
                  children: [
                    Text("View Profile", style: TextStyle(color: kPrimaryGreen, fontWeight: FontWeight.bold)),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 16, color: kPrimaryGreen),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
