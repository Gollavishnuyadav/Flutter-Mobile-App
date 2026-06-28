import 'package:flutter/material.dart';
import 'dart:math';
import '../models/sharepoint_item.dart';
import '../screens/user_profile_screen.dart';
import '../screens/digital_coaching_tool.dart';

class FormsStatusCard extends StatelessWidget {
  final List<SharePointItem> items;
  final VoidCallback? onRefresh; // 🔄 Added callback

  const FormsStatusCard({
    super.key, 
    required this.items, 
    this.onRefresh
  });

  DateTime _getCurrentSaturday() {
    final today = DateTime.now();
    int diff = today.weekday - DateTime.saturday;
    if (diff < 0) diff += 7;
    return DateTime(today.year, today.month, today.day).subtract(Duration(days: diff));
  }

  @override
  Widget build(BuildContext context) {
    final startDate = _getCurrentSaturday();
    final endDate = startDate.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    final filteredItems = items.where((item) {
      try {
        final obsDate = DateTime.parse(item.observationDate);
        return obsDate.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
            obsDate.isBefore(endDate.add(const Duration(seconds: 1)));
      } catch (_) {
        return false;
      }
    }).toList();

    final availableCount = filteredItems.where((i) => i.status == "Open" || i.status == "").length;
    final activeCount = filteredItems.where((i) => i.status == "Accept" || i.status == "Saved" || i.status == "Accpet").length;
    final completedCount = filteredItems.where((i) => i.status == "Completed" || i.status == "Cancel").length;
    final totalCount = filteredItems.length;

    final categories = [
      {'name': 'Checker Lead', 'short': 'Checker', 'color': Colors.blue},
      {'name': 'Driver', 'short': 'Driver', 'color': Colors.green},
      {'name': 'Distribution', 'short': 'CCBF', 'color': Colors.amber},
      {'name': 'Forklift Operator', 'short': 'Forklift', 'color': Colors.deepOrange},
      {'name': 'Gate Checker', 'short': 'Gate', 'color': Colors.deepPurple},
      {'name': 'General Laborer', 'short': 'General', 'color': Colors.teal},
      {'name': 'Order Builder', 'short': 'Order', 'color': Colors.orange},
      {'name': 'Parcel packer', 'short': 'Parcel', 'color': Colors.pink},
      {'name': 'Warehouse Supervisor', 'short': 'Warehouse', 'color': Colors.lightBlue},
      {'name': 'Sales Merchandiser', 'short': 'Sales', 'color': Colors.red},
    ];

    bool isPending(String status) =>
        status == "Open" || status == "Accept" || status == "Saved" || status == "Accpet" || status == "";
    bool isCompleted(String status) =>
        status == "Completed" || status == "Cancel";

    final pendingItems = filteredItems.where((i) => isPending(i.status)).toList();
    final completedItems = filteredItems.where((i) => isCompleted(i.status)).toList();

    int maxCount = 1;
    for (var cat in categories) {
      final name = (cat['name'] as String).toLowerCase().trim();
      final short = (cat['short'] as String).toLowerCase().trim();

      int pCount = pendingItems.where((i) {
        final d = i.designation.toLowerCase().trim();
        return d == name || d == short;
      }).length;

      int cCount = completedItems.where((i) {
        final d = i.designation.toLowerCase().trim();
        return d == name || d == short;
      }).length;

      maxCount = max(maxCount, max(pCount, cCount));
    }
    if (maxCount == 0) maxCount = 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _statusRow(Icons.list, 'Forms Available', availableCount),
                    const SizedBox(height: 12),
                    _statusRow(Icons.list, 'Active Forms', activeCount),
                    const SizedBox(height: 12),
                    _statusRow(Icons.list, 'Completed Forms', completedCount),
                  ],
                ),
              ),
              Column(
                children: [
                  const Text('Completed Forms', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  _progressCircle(completedCount, totalCount),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () async {
                // 🔄 Wait for return and refresh
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DashboardScreen()),
                );
                if (onRefresh != null) onRefresh!();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC00000),
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                elevation: 2,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app, size: 22),
                  SizedBox(width: 10),
                  Text('Click to Observe Associates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 32),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text('Report', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),

        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              SizedBox(
                height: 200,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        double val = maxCount * (1 - (index * 0.2));
                        return Text(val % 1 == 0 ? val.toInt().toString() : val.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 10, color: Colors.grey));
                      }),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: _buildCategoryGroup('Pending', pendingItems, categories, maxCount)),
                          Container(width: 1, color: Colors.grey.shade100, height: 160),
                          Expanded(child: _buildCategoryGroup('Completed', completedItems, categories, maxCount)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: categories.map((cat) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: cat['color'] as Color, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 4),
                      Text(cat['short'] as String, style: const TextStyle(fontSize: 10, color: Colors.black87)),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text('Resources', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),

        _resourceItem(
          context: context,
          icon: Icons.person_search,
          title: 'View your profile',
          bgColor: Colors.purple.shade50,
          iconColor: Colors.purple,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const UserProfileScreen()),
            );
            if (onRefresh != null) onRefresh!();
          },
        ),
        _resourceItem(
          context: context,
          icon: Icons.play_circle_fill,
          title: 'Library',
          bgColor: Colors.blue.shade50,
          iconColor: Colors.blue,
          onTap: () {},
        ),
        _resourceItem(
          context: context,
          icon: Icons.picture_as_pdf,
          title: 'User Guide',
          bgColor: Colors.brown.shade50,
          iconColor: Colors.brown,
          onTap: () {},
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildCategoryGroup(String label, List<SharePointItem> groupItems, List<Map<String, dynamic>> categories, int maxCount) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: categories.map((cat) {
              final name = (cat['name'] as String).toLowerCase().trim();
              final short = (cat['short'] as String).toLowerCase().trim();

              final count = groupItems.where((i) {
                final d = i.designation.toLowerCase().trim();
                return d == name || d == short;
              }).length;

              if (count == 0) return const SizedBox.shrink();

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('$count', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Container(
                    width: 14,
                    height: (count / maxCount) * 150,
                    decoration: BoxDecoration(color: cat['color'] as Color, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _statusRow(IconData icon, String label, int count) {
    return Row(
      children: [
        Icon(icon, size: 24, color: Colors.black87),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          Text('$count', style: const TextStyle(fontSize: 13, color: Colors.black54)),
        ]),
      ],
    );
  }

  Widget _progressCircle(int completed, int total) {
    return Stack(alignment: Alignment.center, children: [
      SizedBox(height: 80, width: 80, child: CircularProgressIndicator(value: total == 0 ? 0 : completed / total, strokeWidth: 8, backgroundColor: Colors.grey.shade100, valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC0504D)))),
      Column(mainAxisSize: MainAxisSize.min, children: [
        Text('$completed of $total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const Text('Done', style: TextStyle(color: Colors.grey, fontSize: 11)),
      ]),
    ]);
  }

  Widget _resourceItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
