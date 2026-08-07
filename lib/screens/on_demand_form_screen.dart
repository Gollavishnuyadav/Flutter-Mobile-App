import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';
import '../models/employee_model.dart';

class OnDemandFormScreen extends StatefulWidget {
  const OnDemandFormScreen({super.key});

  @override
  State<OnDemandFormScreen> createState() => _OnDemandFormScreenState();
}

class _OnDemandFormScreenState extends State<OnDemandFormScreen> {
  DateTime _selectedDate = DateTime.now();

  static const List<String> _formTypes = [
    'Checker Lead',
    'Driver',
    'Distribution',
    'Forklift Operator',
    'Gate Checker',
    'General Laborer',
    'Order Builder',
    'Parcel packer',
    'Warehouse Supervisor',
    'Sales Merchandiser',
  ];

  static const Map<String, String> _formTypeToId = {
    'Checker Lead': '1',
    'Driver': '2',
    'Distribution': '3',
    'Forklift Operator': '4',
    'Gate Checker': '5',
    'General Laborer': '6',
    'Order Builder': '7',
    'Parcel packer': '8',
    'Warehouse Supervisor': '9',
    'Sales Merchandiser': '10',
  };

  String? _selectedFormType;
  String _idType = 'FL ID';

  List<Employee> _allEmployees = [];
  List<String> _flIds = [];
  String? _selectedFLID;
  Employee? _selectedEmployee;

  bool _isLoadingEmployees = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedFormType = _formTypes.first;
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    if (!mounted) return;
    setState(() => _isLoadingEmployees = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final graphService = GraphService(authService.accessToken!);

      final rawItems = await graphService.fetchListItems(
        GraphService.siteId,
        GraphService.employeeListId,
      );

      _allEmployees = rawItems.map((e) => Employee.fromJson(e)).toList();

      final ids = _allEmployees
          .map((e) => e.flid)
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();
      ids.sort();

      if (mounted) {
        setState(() {
          _flIds = ids;
          _isLoadingEmployees = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching employees: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load FL IDs: $e")),
        );
        setState(() => _isLoadingEmployees = false);
      }
    }
  }

  void _onFLIDChanged(String? val) {
    setState(() {
      _selectedFLID = val;
      if (val != null) {
        _selectedEmployee = _allEmployees.firstWhere(
          (e) => e.flid == val,
          orElse: () => Employee(flid: '', name: '', email: ''),
        );
      } else {
        _selectedEmployee = null;
      }
    });
  }

  Future<void> _addRecord() async {
    if (_selectedFormType == null || _selectedFLID == null || _selectedEmployee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a Form Type and FL ID")),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final graphService = GraphService(authService.accessToken!);

      // Observation date format - Using standard ISO string for Graph API
      final String formattedDate = _selectedDate.toIso8601String();

      // Mapping fields with correct data types to prevent 500 errors
      final payload = {
        "Title": _selectedEmployee!.name,               // Employee Name
        "field_1": _selectedFLID,                        // Selected FL ID
        "field_2": authService.userName ?? "Unknown",   // Supervisor Name (displayName)
        "field_3": "Accept",                             // field_3 = Accept
        "field_4": formattedDate,                        // field_4 = Observation Date
        "field_6": _selectedFormType,                    // field_6 = Selected Form Type
        "field_7": "Palm Beach Distribution Center - 3C22", // field_7 = Location
        "field_8": "Palm Beach Distribution Center - 3C22", // field_8 = Organization unit data
        "field_13": _selectedEmployee!.email,            // field_13 = Employee Email
        "field_14": authService.userEmail ?? "",         // field_14 = Supervisor Email
        "field_22": true,                                // field_22 = true (Boolean for Yes/No)
        "FormID": _formTypeToId[_selectedFormType],      // FormID = Selected Form ID (1-10)
        "Partial_Saved_Status": "1",                     // Partial_Saved_Status = "1" (String for Text field)
      };

      await graphService.createFormSubmission(
        siteId: GraphService.siteId,
        listId: GraphService.onDemandTargetListId,
        fields: payload,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Record added successfully"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Submission Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Submission failed: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final supervisorName = authService.userName ?? "Loading...";
    final supervisorEmail = authService.userEmail ?? "Loading...";

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel("Observation Date"),
                    _buildDatePickerField(),
                    const SizedBox(height: 20),
                    _buildFieldLabel("Form Type*", isRequired: true),
                    _buildDropdownField(
                      value: _selectedFormType,
                      items: _formTypes,
                      onChanged: (val) => setState(() => _selectedFormType = val),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSelectionTile(
                            label: "FL ID",
                            isSelected: _idType == 'FL ID',
                            onTap: () => setState(() => _idType = 'FL ID'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildSelectionTile(
                            label: "FT ID",
                            isSelected: _idType == 'FT ID',
                            onTap: () => setState(() => _idType = 'FT ID'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildFieldLabel("$_idType*", isRequired: true),
                    if (_isLoadingEmployees)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      _buildDropdownField(
                        value: _selectedFLID,
                        items: _flIds,
                        onChanged: _onFLIDChanged,
                        hint: "Select $_idType",
                      ),
                    const SizedBox(height: 20),
                    _buildFieldLabel("Employee Name"),
                    _buildReadOnlyField(_selectedEmployee?.name ?? ""),
                    const SizedBox(height: 20),
                    _buildFieldLabel("Employee Email"),
                    _buildReadOnlyField(_selectedEmployee?.email ?? ""),
                    const SizedBox(height: 20),
                    _buildFieldLabel("Supervisor Name"),
                    _buildReadOnlyField(supervisorName),
                    const SizedBox(height: 20),
                    _buildFieldLabel("Supervisor Email"),
                    _buildReadOnlyField(supervisorEmail),
                    const SizedBox(height: 20),
                    _buildFieldLabel("Location"),
                    _buildReadOnlyField("Palm Beach Distribution Center - 3C22"),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 16.0, top: 8.0),
            child: Text(
              "On Demand Form",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: RichText(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: isRequired ? Colors.red[800] : Colors.grey[600],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          children: isRequired
              ? [
                  const TextSpan(
                    text: "*",
                    style: TextStyle(color: Colors.red),
                  )
                ]
              : [],
        ),
      ),
    );
  }

  Widget _buildDatePickerField() {
    return InkWell(
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (picked != null && picked != _selectedDate) {
          setState(() {
            _selectedDate = picked;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMMM dd, yyyy').format(_selectedDate),
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Icon(Icons.calendar_month, color: Colors.grey[600]),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? hint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE5B9BA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: hint != null ? Text(hint) : null,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
      ),
    );
  }

  Widget _buildSelectionTile({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3DADA) : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black87 : Colors.grey[600],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.red : Colors.grey[500]!,
                  width: 2,
                ),
                color: isSelected ? Colors.red[300] : Colors.transparent,
              ),
              child: Icon(
                Icons.check,
                size: 16,
                color: isSelected ? Colors.white : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _addRecord,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC00000),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      "Add record",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.home, color: Color(0xFF1B2C56), size: 30),
            ),
          ),
        ],
      ),
    );
  }
}
