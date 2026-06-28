import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';
import '../models/sharepoint_item.dart';
import '../widgets/digital_coaching_card.dart';
import '../widgets/forms_status_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  late Future<List<SharePointItem>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  void _loadReportData() {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    if (authService.accessToken == null) return;

    final graphService = GraphService(authService.accessToken!);
    
    final today = DateTime.now();
    int diff = today.weekday - DateTime.saturday;
    if (diff < 0) diff += 7;
    final startDate = today.subtract(Duration(days: diff));
    final endDate = startDate.add(const Duration(days: 6));

    setState(() {
      _itemsFuture = _fetchFilteredItems(
        graphService, 
        authService.userEmail, 
        startDate,
        endDate
      );
    });
  }

  Future<List<SharePointItem>> _fetchFilteredItems(
      GraphService graphService, 
      String? userEmail,
      DateTime start,
      DateTime end
  ) async {
    try {
      final siteId = await graphService.getSiteId();
      final listId = await graphService.getListId(siteId);
      final rawItems = await graphService.fetchListItems(siteId, listId);
      
      final allItems = rawItems.map((e) => SharePointItem.fromJson(e)).toList();
      
      if (userEmail == null) return [];

      final userItems = allItems.where((item) {
        return item.editorEmail.toLowerCase().trim() == userEmail.toLowerCase().trim();
      }).toList();

      final weeklyItems = userItems.where((item) {
        try {
          final obsDate = DateTime.parse(item.observationDate);
          final cleanStart = DateTime(start.year, start.month, start.day);
          final cleanEnd = DateTime(end.year, end.month, end.day, 23, 59, 59);
          return obsDate.isAfter(cleanStart.subtract(const Duration(seconds: 1))) && 
                 obsDate.isBefore(cleanEnd.add(const Duration(seconds: 1)));
        } catch (_) {
          return false;
        }
      }).toList();

      // Return weekly items if found, else user items for debugging/fallback
      return weeklyItems.isNotEmpty ? weeklyItems : (userItems.isNotEmpty ? userItems : []);
    } catch (e) {
      debugPrint("Error in _fetchFilteredItems: $e");
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        toolbarHeight: 100,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: CircleAvatar(
            backgroundColor: Colors.grey.shade200,
            child: authService.userPhotoBytes != null
                ? ClipOval(
                    child: Image.memory(
                      authService.userPhotoBytes!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(Icons.person, color: Colors.grey),
          ),
        ),
        title: Image.asset(
          'assets/Home_Logo.png',
          height: 70,
          fit: BoxFit.contain,
          errorBuilder: (c, e, s) => const Text('Home', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        actions: [
          // 🔄 Removed manual refresh button
          IconButton(icon: const Icon(Icons.logout, color: Colors.black), onPressed: () => authService.logout()),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadReportData();
          await _itemsFuture;
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(), // Important for RefreshIndicator
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner/Logo Image
              SizedBox(
                width: double.infinity,
                height: 180,
                child: Image.asset('assets/Home_Logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('Digital Coaching Tool', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              const DigitalCoachingCard(),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('Forms Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              FutureBuilder<List<SharePointItem>>(
                future: _itemsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(padding: EdgeInsets.all(32.0), child: Center(child: CircularProgressIndicator()));
                  }
                  
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              "Connection failed. Please check your internet.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _loadReportData,
                              child: const Text("Retry Connection"),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  
                  final items = snapshot.data ?? [];
                  return Column(
                    children: [
                      // Pass refresh callback to the card so it can trigger refresh on return
                      FormsStatusCard(
                        items: items, 
                        onRefresh: _loadReportData,
                      ),
                      if (items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            "No records found for this week.",
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
