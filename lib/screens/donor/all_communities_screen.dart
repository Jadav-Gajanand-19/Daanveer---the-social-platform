import 'package:flutter/material.dart';
import 'community_detail_screen.dart';

class AllCommunitiesScreen extends StatelessWidget {
  const AllCommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // Modern light grey
      appBar: AppBar(
        title: const Text(
          'Find Communities',
          style: TextStyle(fontWeight: FontWeight.w800, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 10,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final color = Colors.primaries[index % Colors.primaries.length];
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                   Navigator.push(context, MaterialPageRoute(builder: (context) => CommunityDetailScreen(
                      communityId: 'static_community_${index + 1}',
                      name: 'Community Group ${index + 1}',
                      members: '${(index + 2) * 100} members',
                      themeColor: color,
                    )));
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                       Hero(
                         tag: 'community_c${index + 1}',
                         child: Container(
                           width: 60, height: 60,
                           decoration: BoxDecoration(
                             color: color.withOpacity(0.1),
                             borderRadius: BorderRadius.circular(16),
                           ),
                           child: Center(
                             child: Text(
                               'C${index + 1}',
                               style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 22),
                             ),
                           ),
                         ),
                       ),
                       const SizedBox(width: 16),
                       Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(
                               'Community Group ${index + 1}',
                               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                             ),
                             const SizedBox(height: 4),
                             Text(
                               'Connecting people for good cause.',
                               style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                               maxLines: 1, 
                               overflow: TextOverflow.ellipsis,
                             ),
                             const SizedBox(height: 8),
                             Row(
                               children: [
                                 Icon(Icons.group_outlined, size: 14, color: Colors.grey.shade500),
                                 const SizedBox(width: 4),
                                 Text(
                                   '${(index + 2) * 100} Members',
                                   style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
                                 ),
                                 const SizedBox(width: 12),
                                 Icon(Icons.public, size: 14, color: Colors.grey.shade500),
                                 const SizedBox(width: 4),
                                 Text(
                                   'Public',
                                   style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
                                 ),
                               ],
                             ),
                           ],
                         ),
                       ),
                       Container(
                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                         decoration: BoxDecoration(
                           color: const Color(0xFF00A86B).withOpacity(0.1),
                           borderRadius: BorderRadius.circular(20),
                         ),
                         child: const Text('Join', style: TextStyle(color: Color(0xFF00A86B), fontWeight: FontWeight.bold, fontSize: 12)),
                       ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
