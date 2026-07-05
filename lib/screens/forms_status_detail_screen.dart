import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';
import '../models/sharepoint_item.dart';
import '../utils/date_utils.dart';
import 'checker_lead_form_screen.dart';

class FormsStatusDetailScreen extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;

  const FormsStatusDetailScreen({
    super.key,
    required this.startDate,
    required this.endDate,
  });

  @override
  State<FormsStatusDetailScreen> createState() => _FormsStatusDetailScreenState();
}

class _FormsStatusDetailScreenState extends State<FormsStatusDetailScreen> {
  bool _isLoading = true;
  List<SharePointItem> _allUserItems = [];
  String _selectedFilter = 'Accepted'; // Default filter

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
        _allUserItems = allItems.where((item) {
          bool matchesUser = item.editorEmail.toLowerCase().trim() == userEmail;
          bool inDateRange = false;
          
          final obsDate = AppDateUtils.parseSharePointDate(item.observationDate);
          if (obsDate != null) {
            inDateRange = obsDate.isAfter(widget.startDate.subtract(const Duration(seconds: 1))) &&
                          obsDate.isBefore(widget.endDate.add(const Duration(seconds: 1)));
          }
          
          return matchesUser && inDateRange;
        }).toList();
      }
    } catch (e) {
      debugPrint("Error loading forms status detail: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<SharePointItem> get _acceptedItems => _allUserItems.where((i) => i.status == 'Accept' || i.status == 'Accpet').toList();
  List<SharePointItem> get _savedItems => _allUserItems.where((i) => i.status == 'Saved').toList();
  List<SharePointItem> get _completedItems => _allUserItems.where((i) => i.status == 'Completed').toList();

  List<SharePointItem> get _displayItems {
    if (_selectedFilter == 'Accepted') return _acceptedItems;
    if (_selectedFilter == 'Saved') return _savedItems;
    if (_selectedFilter == 'Completed') return _completedItems;
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        backgroundColor: Colors.white,
        mini: false,
        shape: const CircleBorder(),
        child: const Icon(Icons.home, color: Color(0xFF5D6D7E)),
      ),
      body: Column(
        children: [
          // Header
          Stack(
            children: [
              Container(
                height: 180,
                width: double.infinity,
                color: Colors.white,
                child: Center(
                  child: Image.asset(
                    'assets/Home_Logo.png',
                    height: 120,
                    fit: BoxFit.contain,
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
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                'Forms',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Status Selectors
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatusBox('Accepted', _acceptedItems.length, Colors.blue, _selectedFilter == 'Accepted'),
                _buildStatusBox('Saved', _savedItems.length, Colors.orange, _selectedFilter == 'Saved'),
                _buildStatusBox('Completed', _completedItems.length, Colors.green, _selectedFilter == 'Completed'),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Items List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _displayItems.isEmpty
                    ? Center(child: Text("No items found for $_selectedFilter"))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _displayItems.length,
                        itemBuilder: (context, index) {
                          final item = _displayItems[index];
                          return GestureDetector(
                            onTap: () async {
                              if (item.status != 'Completed') {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CheckerLeadFormScreen(item: item),
                                  ),
                                );
                                _loadData();
                              }
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.person, color: Colors.black, size: 24),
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
                                          "${item.employeeId}-Adhoc Form",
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

  Widget _buildStatusBox(String label, int count, Color color, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = label),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : const Color(0xFF7B8D91),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))]
                : [],
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? Colors.black : Colors.white70,
                ),
              ),
              const SizedBox(height: 8),
              if (isSelected)
                Container(
                  height: 3,
                  width: 40,
                  color: color,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
