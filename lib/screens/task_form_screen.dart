import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sharepoint_item.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';

class TaskFormScreen extends StatefulWidget {
  final SharePointItem item;

  const TaskFormScreen({super.key, required this.item});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  String? _selectedStatus;
  bool _isSubmitting = false;

  final List<String> _statusOptions = ['Accept', 'Cancel'];

  Future<void> _submitForm() async {
    if (_selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a status')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      if (authService.accessToken == null) throw Exception("Access token missing");

      final graphService = GraphService(authService.accessToken!);
      final siteId = await graphService.getSiteId();
      final listId = await graphService.getListId(siteId);

      // 🔹 Prepare update fields including logged-in user info
      Map<String, dynamic> updateFields = {
        'field_3': _selectedStatus, // Status
      };

      // If we have logged-in user info, "put" it in the record
      if (authService.userName != null) {
        updateFields['field_2'] = authService.userName; // Supervisor Name
      }
      if (authService.userEmail != null) {
        updateFields['field_14'] = authService.userEmail; // Editor Email
      }

      await graphService.updateListItem(
        siteId: siteId,
        listId: listId,
        itemId: widget.item.id,
        fields: updateFields,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Form updated successfully by ${authService.userName ?? "user"}')),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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

            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Text(
                'Task Form',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Form Fields
            _buildReadOnlyField('Observation Date', widget.item.observationDate),
            _buildReadOnlyField('Employee ID', widget.item.employeeId),
            _buildReadOnlyField('Employee Name', widget.item.employeeName),
            _buildReadOnlyField('Location', widget.item.location),
            _buildReadOnlyField('Organisation Unit', widget.item.team),

            // Status Dropdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C6C6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatus,
                    hint: const Text(
                      'Status',
                      style: TextStyle(color: Color(0xFFC00000), fontWeight: FontWeight.bold),
                    ),
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                    items: _statusOptions.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        _selectedStatus = newValue;
                      });
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE57373),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Submit',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.home, color: Color(0xFF5D6D7E)),
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
