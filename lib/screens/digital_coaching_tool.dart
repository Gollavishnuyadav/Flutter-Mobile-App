import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';
import '../models/sharepoint_item.dart';
import 'forms_available_screen.dart';
import 'forms_status_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  int _availableFormsCount = 0;
  int _formsCount = 0; // 🔹 Added count for non-open forms
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _calculateDates();
    _loadData();
  }

  void _calculateDates() {
    final today = DateTime.now();
    int diff = today.weekday - DateTime.saturday;
    if (diff < 0) diff += 7;
    _startDate = DateTime(today.year, today.month, today.day).subtract(Duration(days: diff));
    _endDate = _startDate.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      if (authService.accessToken == null) return;

      final graphService = GraphService(authService.accessToken!);
      final siteId = await graphService.getSiteId();
      final listId = await graphService.getListId(siteId);
      final rawItems = await graphService.fetchListItems(siteId, listId);
      
      final allItems = rawItems.map((e) => SharePointItem.fromJson(e)).toList();
      final userEmail = authService.userEmail?.toLowerCase().trim();

      if (userEmail != null) {
        // 🔹 Filter for User and Date Range first
        final userWeeklyItems = allItems.where((item) {
          bool matchesUser = item.editorEmail.toLowerCase().trim() == userEmail;
          bool inDateRange = false;
          try {
            final obsDate = DateTime.parse(item.observationDate);
            inDateRange = obsDate.isAfter(_startDate.subtract(const Duration(seconds: 1))) &&
                          obsDate.isBefore(_endDate.add(const Duration(seconds: 1)));
          } catch (_) {}
          return matchesUser && inDateRange;
        }).toList();

        if (mounted) {
          setState(() {
            // 🔹 Available Forms (Open or empty)
            _availableFormsCount = userWeeklyItems.where((item) => 
              item.status == "Open" || item.status == ""
            ).length;

            // 🔹 Forms (Not Open and Not empty)
            _formsCount = userWeeklyItems.where((item) => 
              item.status != "Open" && item.status.isNotEmpty
            ).length;
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading dashboard data: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final dateRangeStr = "${DateFormat('d MMMM').format(_startDate)} to ${DateFormat('d MMMM yyyy').format(_endDate)}";

    return Scaffold(
      backgroundColor: Colors.grey[100],
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pop(context),
        backgroundColor: const Color(0xFFC00000),
        child: const Icon(Icons.home, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🔴 Header with image
            Stack(
              children: [
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/Home_Logo.png'),
                      fit: BoxFit.contain,
                    ),
                    color: Colors.white,
                  ),
                ),
                Container(
                  height: 220,
                  color: Colors.black.withOpacity(0.1),
                ),
                Positioned(
                  left: 16,
                  top: 40,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Positioned(
                  left: 16,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Digital Coaching Tool",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              )
            else ...[
              // 📅 Date Card
              _buildCard(
                icon: Icons.calendar_today,
                iconColor: Colors.orange,
                title: dateRangeStr,
                subtitle: "Week of Observation",
                trailing: "",
              ),

              // 📄 Forms Available
              _buildCard(
                icon: Icons.track_changes,
                iconColor: Colors.purple,
                title: "Forms Available",
                subtitle: "Forms to be accepted",
                trailing: _availableFormsCount.toString(),
                onTap: () async {
                  // 🔄 AUTO REFRESH: Wait for return and then load data
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FormsAvailableScreen(
                        startDate: _startDate,
                        endDate: _endDate,
                      ),
                    ),
                  );
                  _loadData();
                },
              ),

              // ✅ Forms
              _buildCard(
                icon: Icons.verified,
                iconColor: Colors.green,
                title: "Forms",
                subtitle: "Accepted forms, Saved forms, Completed forms",
                trailing: _formsCount.toString(), // 🔹 Showing dynamic count instead of "View"
                onTap: () async {
    // 🔄 AUTO REFRESH: Wait for return and then load data
                await Navigator.push(
                context,
                MaterialPageRoute(
                builder: (context) => FormsStatusDetailScreen(
                startDate: _startDate,
                endDate: _endDate,
                ),
                ),
                );
                _loadData();
                },
              ),

              // 🟢 On Demand
              _buildCard(
                icon: Icons.touch_app,
                iconColor: Colors.lightGreen,
                title: "On Demand Form",
                subtitle: "Generate adhoc form",
                trailing: "",
              ),
            ],
          ],
        ),
      ),
    );
  }

  // 🔹 Reusable Card Widget
  Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String trailing,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.2),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 16),

              // Text section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    if (subtitle.isNotEmpty)
                      Text(subtitle,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ],
                ),
              ),

              if (trailing.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    trailing,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
