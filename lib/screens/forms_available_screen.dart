import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';
import '../models/sharepoint_item.dart';
import 'task_form_screen.dart';

class FormsAvailableScreen extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;

  const FormsAvailableScreen({
    super.key,
    required this.startDate,
    required this.endDate,
  });

  @override
  State<FormsAvailableScreen> createState() => _FormsAvailableScreenState();
}

class _FormsAvailableScreenState extends State<FormsAvailableScreen> {
  bool _isLoading = true;
  List<SharePointItem> _filteredItems = [];
  List<SharePointItem> _displayItems = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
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
        _filteredItems = allItems.where((item) {
          bool matchesUser = item.editorEmail.toLowerCase().trim() == userEmail;
          bool isOpen = item.status == "Open" || item.status == "";
          bool inDateRange = false;
          try {
            final obsDate = DateTime.parse(item.observationDate);
            inDateRange = obsDate.isAfter(widget.startDate.subtract(const Duration(seconds: 1))) &&
                          obsDate.isBefore(widget.endDate.add(const Duration(seconds: 1)));
          } catch (_) {}

          return matchesUser && isOpen && inDateRange;
        }).toList();

        setState(() {
          _displayItems = _filteredItems;
        });
      }
    } catch (e) {
      debugPrint("Error loading forms: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _displayItems = _filteredItems.where((item) {
        final name = item.employeeName.toLowerCase();
        final id = item.employeeId.toLowerCase();
        final searchLower = query.toLowerCase();
        return name.contains(searchLower) || id.contains(searchLower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        backgroundColor: Colors.white,
        mini: false,
        shape: const CircleBorder(),
        child: const Icon(Icons.home, color: Color(0xFF5D6D7E)),
      ),
      body: Column(
        children: [
          // Header with Image
          Stack(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/Home_Logo2.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.1),
                      Colors.grey[100]!.withOpacity(0.8),
                      Colors.grey[100]!,
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 40,
                left: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.3),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              const Positioned(
                bottom: 20,
                left: 20,
                child: Text(
                  "Forms Available",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search',
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: const Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),

          // List of Forms
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _displayItems.isEmpty
                    ? const Center(child: Text("No forms available"))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _displayItems.length,
                        itemBuilder: (context, index) {
                          final item = _displayItems[index];
                          return GestureDetector(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TaskFormScreen(item: item),
                                ),
                              );
                              if (result == true) {
                                _loadData(); // Refresh list if something was updated
                              }
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Colors.transparent,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.person, color: Colors.blue, size: 30),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.employeeName,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          item.employeeId,
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7D52B5),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      item.designation,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
