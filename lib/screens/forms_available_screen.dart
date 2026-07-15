import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';
import '../models/sharepoint_item.dart';
import '../utils/date_utils.dart';
import 'task_form_screen.dart';
import 'checker_lead_form_screen.dart';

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
  List<SharePointItem> _allUserItems = [];
  List<SharePointItem> _displayItems = [];
  final TextEditingController _searchController = TextEditingController();
  final _storage = const FlutterSecureStorage();
  Map<String, bool> _hasDraft = {};

  @override
  void initState() {
    super.initState();
    _loadData();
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
        final userItems = allItems.where((item) {
          return item.editorEmail == userEmail || userEmail.contains(item.editorEmail);
        }).toList();

        final weeklyOpenItems = userItems.where((item) {
          bool isOpen = item.status == "Open" || item.status == "";
          bool inDateRange = false;
          final obsDate = AppDateUtils.parseSharePointDate(item.observationDate);
          if (obsDate != null) {
            inDateRange = obsDate.isAfter(widget.startDate.subtract(const Duration(seconds: 1))) &&
                          obsDate.isBefore(widget.endDate.add(const Duration(seconds: 1)));
          }
          return isOpen && inDateRange;
        }).toList();

        // Fallback: If weekly is empty, show all open items for this user
        final fallbackItems = userItems.where((item) => item.status == "Open" || item.status == "").toList();

        setState(() {
          _allUserItems = weeklyOpenItems.isNotEmpty ? weeklyOpenItems : fallbackItems;
          _displayItems = _allUserItems;
        });
        
        await _checkDrafts();
      }
    } catch (e) {
      debugPrint("Error loading forms available: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _checkDrafts() async {
    Map<String, bool> drafts = {};
    for (var item in _allUserItems) {
      final key = 'draft_${item.employeeId}_${item.observationDate.replaceAll(':', '_')}';
      final val = await _storage.read(key: key);
      drafts[item.id] = val != null;
    }
    if (mounted) {
      setState(() => _hasDraft = drafts);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _displayItems = _allUserItems.where((item) {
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
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search',
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                suffixIcon: const Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _displayItems.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(child: Text("No forms available")),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _displayItems.length,
                          itemBuilder: (context, index) {
                            final item = _displayItems[index];
                            final hasDraft = _hasDraft[item.id] ?? false;
                            
                            return GestureDetector(
                              onTap: () async {
                                Widget targetScreen;
                                if (item.designation.toLowerCase().contains('checker')) {
                                  targetScreen = CheckerLeadFormScreen(item: item);
                                } else {
                                  targetScreen = TaskFormScreen(item: item);
                                }

                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => targetScreen),
                                );
                                if (result == true) {
                                  _loadData();
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
                                ),
                                child: Row(
                                  children: [
                                    Stack(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: Colors.blue.withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.person, color: Colors.blue, size: 28),
                                        ),
                                        if (hasDraft)
                                          Positioned(
                                            right: 0,
                                            bottom: 0,
                                            child: Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                color: Colors.orange[700],
                                                shape: BoxShape.circle,
                                                border: Border.all(color: Colors.white, width: 2),
                                              ),
                                              child: const Icon(Icons.edit, color: Colors.white, size: 10),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item.employeeName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 2),
                                          Text(item.employeeId, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                          if (hasDraft)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4.0),
                                              child: Text(
                                                'Draft in progress',
                                                style: TextStyle(color: Colors.orange[700], fontSize: 11, fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(color: const Color(0xFF7D52B5), borderRadius: BorderRadius.circular(4)),
                                      child: Text(
                                        item.designation,
                                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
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
}
