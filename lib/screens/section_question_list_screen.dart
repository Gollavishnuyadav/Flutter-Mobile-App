import 'package:flutter/material.dart';
import '../models/form_models.dart';

class SectionQuestionListScreen extends StatefulWidget {
  final FormSection section;
  final List<TemplateQuestion> questions;
  final VoidCallback? onStateChanged;

  const SectionQuestionListScreen({
    super.key,
    required this.section,
    required this.questions,
    this.onStateChanged,
  });

  @override
  State<SectionQuestionListScreen> createState() => _SectionQuestionListScreenState();
}

class _SectionQuestionListScreenState extends State<SectionQuestionListScreen> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _getController(TemplateQuestion q) {
    if (!_controllers.containsKey(q.id)) {
      _controllers[q.id] = TextEditingController(text: q.comments ?? '');
    }
    return _controllers[q.id]!;
  }

  int get _noCount => widget.questions.where((q) => q.selectedAnswer == 'No').length;

  @override
  Widget build(BuildContext context) {
    final statusText = widget.section.getStatus(_noCount);
    final colorKey = widget.section.getColorKey(_noCount);
    final statusColor = colorKey == 'negative' ? Colors.red : (colorKey == 'warning' ? Colors.orange : Colors.green);
    
    // Hide scorecard if the section has no scoring statuses defined in SharePoint
    final bool showScoreCard = widget.section.scoreStatus.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: Text(widget.section.sectionName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.questions.length,
              itemBuilder: (context, index) {
                final q = widget.questions[index];
                return _buildInlineQuestionCard(q);
              },
            ),
          ),

          if (showScoreCard)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey[200]!)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.analytics_rounded, color: statusColor, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          statusText,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor),
                        ),
                        Text(
                          "Total No Count: $_noCount",
                          style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: Colors.white),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8A80), 
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              elevation: 0,
            ),
            child: const Text('Save & Back', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildInlineQuestionCard(TemplateQuestion q) {
    bool isCommentOnly = q.options.isEmpty;
    bool shouldShowCommentBox = q.showComments || isCommentOnly || q.selectedAnswer == 'No';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  q.questionText,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87, height: 1.4),
                ),
              ),
              if (q.isAnswered)
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
            ],
          ),
          if (q.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                q.description,
                style: TextStyle(fontSize: 13, color: Colors.grey[600], fontStyle: FontStyle.italic),
              ),
            ),
          const SizedBox(height: 16),
          if (!isCommentOnly) ...[
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: q.options.map((opt) {
                bool isSelected = q.selectedAnswer == opt;
                Color activeColor = opt == 'No' ? Colors.red : (opt == 'Yes' ? Colors.green : Colors.blueGrey);
                
                return ChoiceChip(
                  label: Text(opt),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  selected: isSelected,
                  selectedColor: activeColor.withOpacity(0.2),
                  checkmarkColor: activeColor,
                  labelStyle: TextStyle(
                    color: isSelected ? activeColor : Colors.black54,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Colors.grey[100],
                  onSelected: (selected) {
                    setState(() {
                      q.selectedAnswer = opt;
                      q.isAnswered = true;
                    });
                    if (widget.onStateChanged != null) widget.onStateChanged!();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          if (shouldShowCommentBox)
            TextField(
              controller: _getController(q),
              maxLines: isCommentOnly ? 4 : 2,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: isCommentOnly ? 'Enter details here...' : 'Add comments...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
              ),
              onChanged: (val) {
                q.comments = val;
                if (isCommentOnly) q.isAnswered = val.isNotEmpty;
                if (widget.onStateChanged != null) widget.onStateChanged!();
              },
            ),
        ],
      ),
    );
  }
}
