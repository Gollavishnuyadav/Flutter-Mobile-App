import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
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
  String? _targetListId;
  String _formName = "Form";

  final _storage = const FlutterSecureStorage();
  String get _draftKey => 'draft_${widget.item.employeeId}_${widget.item.observationDate.replaceAll(':', '_')}';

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

      final formDetails = await graphService.fetchFormDetails();
      String? matchedFormId;
      
      final designation = widget.item.designation.toLowerCase().trim();

      for (var f in formDetails) {
        final fields = f['fields'] ?? {};
        final name = (fields['FormName'] ?? fields['Title'] ?? '').toString().toLowerCase().trim();
        final fId = IdUtils.normalize(fields['FormID'] ?? fields['field_1']);
        
        if (name == designation || designation.contains(name) || name.contains(designation)) {
          matchedFormId = fId;
          _formName = (fields['FormName'] ?? fields['Title'])?.toString() ?? "Form";
          
          _targetListId = fields['SPListID']?.toString() ?? fields['SP_x0020_ListID']?.toString();
          
          debugPrint("Matched Form: $_formName with Target List ID: $_targetListId");
          break;
        }
      }

      _currentFormId = matchedFormId ?? '1';

      final sectionsRaw = await graphService.fetchListItems(GraphService.siteId, GraphService.formSectionsListId);
      final templateRaw = await graphService.fetchListItems(GraphService.siteId, GraphService.formTemplateListId);

      if (mounted) {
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
        _selectedTimeInRole = widget.item.timeInRole.isNotEmpty ? widget.item.timeInRole : null;

        await _loadDraft();

        setState(() => _isLoading = false);
      }

    } catch (e) {
      debugPrint("CheckerLeadForm Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadDraft() async {
    try {
      final draftStr = await _storage.read(key: _draftKey);
      if (draftStr != null) {
        final Map<String, dynamic> draft = jsonDecode(draftStr);
        if (draft['timeInRole'] != null) _selectedTimeInRole = draft['timeInRole'];
        if (draft['location'] != null) _selectedLocation = draft['location'];
        
        final List<dynamic> questionDrafts = draft['questions'] ?? [];
        for (var qDraft in questionDrafts) {
          final q = _allQuestions.cast<TemplateQuestion?>().firstWhere(
            (element) => element?.id == qDraft['id'],
            orElse: () => null,
          );
          if (q != null) {
            q.loadFromDraft(qDraft);
          }
        }
        debugPrint("Draft restored for $_draftKey");
      }
    } catch (e) {
      debugPrint("Error loading draft: $e");
    }
  }

  Future<void> _persistDraft() async {
    try {
      final draft = {
        'timeInRole': _selectedTimeInRole,
        'location': _selectedLocation,
        'questions': _allQuestions.map((q) => q.toDraftMap()).toList(),
      };
      await _storage.write(key: _draftKey, value: jsonEncode(draft));
      debugPrint("Draft auto-saved for $_draftKey");
    } catch (e) {
      debugPrint("Error auto-saving draft: $e");
    }
  }

  Map<String, dynamic> _buildPayload() {
    // 🔹 Standardizing date format for SharePoint (YYYY-MM-DD)
    String obsDateString = widget.item.observationDate.replaceAll('_', ':');
    try {
      DateTime dt = DateTime.parse(obsDateString);
      obsDateString = DateFormat('yyyy-MM-dd').format(dt);
    } catch (_) {
       // Fallback to today if parsing fails
       obsDateString = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
    
    String? clean(dynamic val) {
      if (val == null) return null;
      String s = val.toString().trim();
      return s.isEmpty ? null : s;
    }

    Map<String, dynamic> fields = {
      "Title": clean(widget.item.employeeName), 
      "field_1": clean(widget.item.employeeId),
      "field_2": clean(widget.item.supervisorName),
      "field_3": "Accept", 
      "field_4": clean(obsDateString),
      "field_5": clean(widget.item.supervisorId),
      "field_6": clean(widget.item.designation),
      "field_7": clean(_selectedLocation ?? widget.item.location),
      "field_8": clean(widget.item.team),
      "field_9": clean(_selectedTimeInRole),
    };

    // 🔹 Calculate numeric scores for Safety and Process sections
    debugPrint("--- Submission Score Calculation Start ---");
    for (var section in _sections) {
      // 🔹 Enhanced Matching Logic: Check sectionId, SharePoint ID, and Section Name
      final sectionQuestions = _allQuestions.where((q) {
        final qSid = q.sectionId.toString().trim();
        final sSid = section.sectionId.toString().trim();
        final sId = section.id.toString().trim();
        final sName = section.sectionName.trim().toLowerCase();
        
        bool isMatch = qSid == sSid || qSid == sId || (qSid.isNotEmpty && sName.contains(qSid.toLowerCase()));
        return isMatch;
      }).toList();
      
      int sectionScore = 0;
      for (var q in sectionQuestions) {
        if (q.isAnswered && q.selectedAnswer != null) {
          String answer = q.selectedAnswer!.trim();
          
          // 1. Try to get weight from scoringWeights map (field_9)
          int weight = q.scoringWeights[answer] ?? 0;
          if (weight == 0) {
             for (var entry in q.scoringWeights.entries) {
               if (entry.key.toLowerCase().trim() == answer.toLowerCase()) {
                 weight = entry.value;
                 break;
               }
             }
          }

          // 2. Fallback: If no weights defined in JSON, add 1 point if it matches answerToScore
          if (weight == 0 && answer.toLowerCase() == q.answerToScore.toLowerCase().trim()) {
            weight = 1;
          }
          
          sectionScore += weight;
        }
      }

      String lowerName = section.sectionName.toLowerCase();
      // 🔹 Sending scores as STRINGS to prevent 500 errors on text columns
      if (lowerName.contains('safety')) {
        fields['field_10'] = sectionScore.toString(); 
      } else if (lowerName.contains('process')) {
        fields['ProcessScore'] = sectionScore.toString(); 
      }
      
      debugPrint("Section Summary: '${section.sectionName}' (Questions: ${sectionQuestions.length}) -> Score: $sectionScore");
    }

    // 🔹 Add all individual question answers to payload
    for (var q in _allQuestions) {
      if (q.isAnswered) {
        dynamic val = clean(q.selectedAnswer ?? (q.isCommentOnly ? q.comments : null));
        if (val != null) {
           // Handle field_22 as boolean if needed, otherwise string
           if (q.internalColumnYesNo == 'field_22') {
              fields[q.internalColumnYesNo] = val.toString().toLowerCase() == 'yes';
           } else if (q.internalColumnYesNo.isNotEmpty) {
              fields[q.internalColumnYesNo] = val.toString();
           }
        }
        
        if (q.internalColumnComments.isNotEmpty) {
          String? commentVal = clean(q.comments);
          if (commentVal != null) {
            fields[q.internalColumnComments] = commentVal;
          }
        }
      }
    }
    
    fields.removeWhere((key, value) => value == null);
    return fields;
  }

  Future<void> _submitForm() async {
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

    final payload = _buildPayload();
    final targetListId = _targetListId ?? GraphService.listId;
    
    debugPrint('--- Submitting Ad-hoc Submission ---');
    debugPrint('Target List: $targetListId');
    debugPrint('Payload: ${jsonEncode(payload)}');

    setState(() => _isSubmitting = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final graphService = GraphService(authService.accessToken!);

      await graphService.createFormSubmission(
        siteId: GraphService.siteId,
        listId: targetListId,
        fields: payload,
      );

      await _storage.delete(key: _draftKey);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Form Submitted Successfully'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint("Submission Error Detailed: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission Failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_formName, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 20),
              child: Image.asset('assets/Home_Logo.png', height: 100),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_targetListId == null)
                     const Padding(
                       padding: EdgeInsets.only(bottom: 8.0),
                       child: Text('Warning: Mapping not found. Using default list.', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                     ),
                  Text(_formName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _buildReadOnlyField('Employee Name', widget.item.employeeName)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildReadOnlyField('Employee ID', widget.item.employeeId)),
                    ],
                  ),
                  _buildDropdownField(
                    'Time in role',
                    ['Below 6 months', 'Above 6 months'],
                    _selectedTimeInRole,
                    (v) {
                      setState(() => _selectedTimeInRole = v);
                      _persistDraft();
                    },
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildReadOnlyField('Supervisor Name', widget.item.supervisorName)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildReadOnlyField('Supervisor ID', widget.item.supervisorId)),
                    ],
                  ),
                  _buildReadOnlyField('Observation Date', widget.item.observationDate),
                  _buildDropdownField(
                    'Location',
                    ['Palm Beach Distribution Center - 3C22'],
                    _selectedLocation,
                    (v) {
                      setState(() => _selectedLocation = v);
                      _persistDraft();
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildActionButton('Partially Save Form', const Color(0xFFC00000), Icons.file_download, () async {
                    await _persistDraft();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Draft saved locally'), backgroundColor: Colors.blue),
                    );
                  }),
                  const SizedBox(height: 24),
                  
                  if (_sections.isEmpty)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(40.0),
                      child: Text("No sections found", style: TextStyle(color: Colors.black54)),
                    )),

                  ..._sections.asMap().entries.map((entry) => _buildSectionTile(entry.value, entry.key)).toList(),

                  const SizedBox(height: 40),
                  const Text('EMPLOYEE DECLARATION', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
                  const Divider(),
                  _buildSummaryRow('Employee Name', widget.item.employeeName),
                  _buildSummaryRow('Employee ID', widget.item.employeeId),
                  _buildSummaryRow('Supervisor Name', widget.item.supervisorName),
                  _buildSummaryRow('Supervisor ID', widget.item.supervisorId),
                  const SizedBox(height: 40),
                  _buildActionButton('Save to SharePoint', const Color(0xFFFF8A80), null, _submitForm),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTile(FormSection section, int index) {
    final sectionQuestions = _allQuestions.where((q) {
      final qSid = q.sectionId.toString().trim();
      final sSid = section.sectionId.toString().trim();
      final sId = section.id.toString().trim();
      return qSid == sSid || qSid == sId || (qSid.isNotEmpty && section.sectionName.contains(qSid));
    }).toList();
    
    final answeredCount = sectionQuestions.where((q) => q.isAnswered).length;
    final isComplete = sectionQuestions.isNotEmpty && sectionQuestions.every((q) => q.isAnswered);
    final hasRequired = sectionQuestions.any((q) => q.isRequired);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SectionQuestionListScreen(
                allSections: _sections,
                initialSectionIndex: index,
                allQuestions: _allQuestions,
                onStateChanged: () {
                  _persistDraft();
                  setState(() {});
                },
              ),
            ),
          );
        },
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isComplete ? Colors.green : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: isComplete ? Colors.green : Colors.grey[300]!, width: 2),
          ),
          child: Center(
            child: Icon(
              isComplete ? Icons.check : Icons.priority_high,
              color: isComplete ? Colors.white : Colors.red,
              size: 20,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                section.sectionName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            if (hasRequired)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Required',
                  style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        subtitle: Text('$answeredCount / ${sectionQuestions.length} Questions Completed'),
        trailing: const Icon(Icons.chevron_right),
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
            child: Text(value, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> options, String? selected, ValueChanged<String?> onChanged) {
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
                value: selected,
                isExpanded: true,
                hint: Text('Select $label'),
                items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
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
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _isSubmitting
            ? const CircularProgressIndicator(color: Colors.white)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) Icon(icon),
                  if (icon != null) const SizedBox(width: 8),
                  Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
          Text(value, style: const TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}
