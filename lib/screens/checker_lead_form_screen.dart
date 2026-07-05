import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sharepoint_item.dart';
import '../models/form_models.dart';
import '../services/auth_service.dart';
import '../services/graph_service.dart';
import 'section_question_list_screen.dart';

class CheckerLeadFormScreen extends StatefulWidget {
  final SharePointItem item;

  const CheckerLeadFormScreen({super.key, required this.item});

  @override
  State<CheckerLeadFormScreen> createState() => _CheckerLeadFormScreenState();
}

class _CheckerLeadFormScreenState extends State<CheckerLeadFormScreen> {
  bool _isLoading = true;
  List<FormSection> _sections = [];
  List<TemplateQuestion> _allQuestions = [];
  String? _selectedTimeInRole;
  String? _selectedLocation;
  bool _isSubmitting = false;
  String? _currentFormId;
  String _formName = "Form";

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  Future<void> _loadFormData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final graphService = GraphService(authService.accessToken!);

      // 1. Fetch Form Details to find the correct FormID
      final formDetails = await graphService.fetchFormDetails();
      String? matchedFormId;
      final designation = widget.item.designation.toLowerCase().trim();

      for (var f in formDetails) {
        final fields = f['fields'] ?? {};
        final name = (fields['FormName'] ?? '').toString().toLowerCase().trim();
        final fId = IdUtils.normalize(fields['FormID']);
        if (name == designation || designation.contains(name) || name.contains(designation)) {
          matchedFormId = fId;
          _formName = fields['FormName']?.toString() ?? "Form";
          break;
        }
      }

      _currentFormId = matchedFormId ?? '1';

      // 2. Fetch Sections and Questions
      final sectionsRaw = await graphService.fetchListItems(GraphService.siteId, GraphService.formSectionsListId);
      final templateRaw = await graphService.fetchListItems(GraphService.siteId, GraphService.formTemplateListId);

      if (mounted) {
        setState(() {
          _sections = sectionsRaw
              .where((s) => IdUtils.normalize(s['fields']?['FormID']) == _currentFormId)
              .map((s) => FormSection.fromJson(s))
              .toList();

          _allQuestions = templateRaw
              .where((q) => IdUtils.normalize(q['fields']?['field_1']) == _currentFormId)
              .map((q) => TemplateQuestion.fromJson(q))
              .toList();
              
          final loc = widget.item.location.trim();
          _selectedLocation = loc.isNotEmpty ? loc : null;
        });
      }
    } catch (e) {
      debugPrint("CheckerLeadForm Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _getNoCount(String sectionId) {
    return _allQuestions
        .where((q) => q.sectionId == sectionId && q.selectedAnswer == 'No')
        .length;
  }

  Future<void> _submitForm({bool isPartial = false}) async {
    // Validation for required questions (only for final submission)
    if (!isPartial) {
      final unansweredRequired = _allQuestions.where((q) => q.isRequired && !q.isAnswered).toList();
      if (unansweredRequired.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please answer all required questions (${unansweredRequired.length} left)'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final graphService = GraphService(authService.accessToken!);
      
      final spId = widget.item.rawFields['id'] ?? widget.item.rawFields['ID'] ?? widget.item.id;

      Map<String, dynamic> fields = {
        'field_3': isPartial ? 'Saved' : 'Completed',
        'field_7': _selectedLocation ?? widget.item.location,
        'field_14': authService.userEmail,
      };

      // 🔹 Dynamic mapping using field_7 and field_8 from Template Questions
      for (var q in _allQuestions) {
        if (q.isAnswered || (q.comments != null && q.comments!.isNotEmpty)) {
          if (q.showOptions && q.internalColumnYesNo.isNotEmpty) {
            fields[q.internalColumnYesNo] = q.selectedAnswer ?? "";
          }
          if (q.showComments && q.internalColumnComments.isNotEmpty) {
            fields[q.internalColumnComments] = q.comments ?? "";
          }
        }
      }

      await graphService.updateListItem(
        siteId: GraphService.siteId,
        listId: GraphService.listId,
        itemId: spId.toString(),
        fields: fields,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isPartial ? 'Form partially saved' : 'Form submitted successfully')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: Text(_formName, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.white, width: double.infinity,
              padding: const EdgeInsets.only(bottom: 20),
              child: Image.asset('assets/Home_Logo.png', height: 100),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_formName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _buildReadOnlyField('Employee Name', widget.item.employeeName)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildReadOnlyField('Employee ID', widget.item.employeeId)),
                    ],
                  ),
                  _buildDropdownField('Time in role', ['Below 6 months', 'Above 6 months'], _selectedTimeInRole, (v) => setState(() => _selectedTimeInRole = v)),
                  Row(
                    children: [
                      Expanded(child: _buildReadOnlyField('Supervisor Name', widget.item.supervisorName)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildReadOnlyField('Supervisor ID', widget.item.supervisorId)),
                    ],
                  ),
                  _buildReadOnlyField('Observation Date', widget.item.observationDate),
                  _buildDropdownField('Location', ['Palm Beach Distribution Center - 3C22'], _selectedLocation, (v) => setState(() => _selectedLocation = v)),
                  const SizedBox(height: 20),
                  _buildActionButton('Partially Save Form', const Color(0xFFC00000), Icons.file_download, () => _submitForm(isPartial: true)),
                  const SizedBox(height: 20),
                  ..._sections.map((section) => _buildSectionTile(section)).toList(),
                  const SizedBox(height: 30),
                  const Text('EMPLOYEE DECLARATION', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
                  const Divider(),
                  _buildSummaryRow('Employee Name', widget.item.employeeName),
                  _buildSummaryRow('Employee ID', widget.item.employeeId),
                  _buildSummaryRow('Supervisor Name', widget.item.supervisorName),
                  _buildSummaryRow('Supervisor ID', widget.item.supervisorId),
                  const SizedBox(height: 40),
                  _buildActionButton('Save to SharePoint', const Color(0xFFFF8A80), null, () => _submitForm(isPartial: false)),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTile(FormSection section) {
    final sectionQuestions = _allQuestions.where((q) => q.sectionId == section.sectionId).toList();
    final answeredCount = sectionQuestions.where((q) => q.isAnswered).length;
    final noCount = _getNoCount(section.sectionId);
    final status = section.getStatus(noCount);
    
    final isSectionRequired = sectionQuestions.any((q) => q.isRequired);

    bool isComplete = false;
    if (sectionQuestions.isNotEmpty) {
      if (isSectionRequired) {
        isComplete = sectionQuestions.every((q) => q.isAnswered);
      } else {
        isComplete = sectionQuestions.any((q) => q.isAnswered);
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () async {
          if (sectionQuestions.isEmpty) return;
          await Navigator.push(context, MaterialPageRoute(builder: (context) => SectionQuestionListScreen(section: section, questions: sectionQuestions)));
          setState(() {}); 
        },
        leading: Container(
          width: 45, height: 45,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isComplete ? Colors.green.shade200 : Colors.red.shade200, width: 2)),
          child: Center(child: Icon(isComplete ? Icons.check_circle : Icons.circle_outlined, color: isComplete ? Colors.green : Colors.red, size: 24)),
        ),
        title: Text(isSectionRequired ? '${section.sectionName} Score: $noCount' : section.sectionName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$answeredCount / ${sectionQuestions.length} Questions Completed'),
            if (isSectionRequired && answeredCount > 0)
              Text(status, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        trailing: SizedBox(
          width: 110,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isSectionRequired && !isComplete)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: const BoxDecoration(color: Colors.red, borderRadius: BorderRadius.all(Radius.circular(4))),
                  child: const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('Required', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12), decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)), child: Text(value, style: const TextStyle(color: Colors.grey, fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> options, String? selected, ValueChanged<String?> onChanged) {
    final Set<String> uniqueItems = options.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    String? effectiveValue = selected?.trim();
    if (effectiveValue != null && effectiveValue.isEmpty) effectiveValue = null;
    if (effectiveValue != null) uniqueItems.add(effectiveValue);
    final List<String> items = uniqueItems.toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: (effectiveValue != null && uniqueItems.contains(effectiveValue)) ? effectiveValue : null,
                isExpanded: true, hint: Text('Select $label'),
                items: items.map((e) => DropdownMenuItem<String>(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, IconData? icon, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity, height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: _isSubmitting ? const CircularProgressIndicator(color: Colors.white) : Row(mainAxisAlignment: MainAxisAlignment.center, children: [if (icon != null) Icon(icon), if (icon != null) const SizedBox(width: 8), Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)), Text(value, style: const TextStyle(color: Colors.grey, fontSize: 16))]));
  }
}
