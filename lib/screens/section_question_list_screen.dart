import 'package:flutter/material.dart';
import '../models/form_models.dart';
import 'process_question_screen.dart';

class SectionQuestionListScreen extends StatefulWidget {
  final FormSection section;
  final List<TemplateQuestion> questions;

  const SectionQuestionListScreen({
    super.key,
    required this.section,
    required this.questions,
  });

  @override
  State<SectionQuestionListScreen> createState() => _SectionQuestionListScreenState();
}

class _SectionQuestionListScreenState extends State<SectionQuestionListScreen> {
  
  int get _noCount => widget.questions.where((q) => q.selectedAnswer == 'No').length;
  bool get _isSectionRequired => widget.questions.any((q) => q.isRequired);
  bool get _isAnyAnswered => widget.questions.any((q) => q.isAnswered);
  bool get _isAllAnswered => widget.questions.every((q) => q.isAnswered);

  Color _getStatusColor(String colorKey) {
    switch (colorKey.toLowerCase()) {
      case 'negative': return Colors.red;
      case 'warning': return Colors.orange;
      case 'positive': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String iconKey) {
    final key = iconKey.toLowerCase();
    if (key.contains('smiley')) return Icons.sentiment_very_satisfied;
    if (key.contains('checkbox')) return Icons.check_circle;
    if (key.contains('warning')) return Icons.error_outline;
    return Icons.help_outline;
  }

  @override
  Widget build(BuildContext context) {
    final statusText = widget.section.getStatus(_noCount);
    final colorKey = widget.section.getColorKey(_noCount);
    final statusColor = _getStatusColor(colorKey);
    
    String iconKey = 'smiley';
    for (var item in widget.section.iconChange) {
      if (item is Map && item.containsKey(_noCount.toString())) {
        iconKey = item[_noCount.toString()];
        break;
      }
    }
    final statusIcon = _getStatusIcon(iconKey);

    // Completion status for display
    bool isComplete = _isSectionRequired ? _isAllAnswered : _isAnyAnswered;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.section.sectionName),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: widget.questions.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final q = widget.questions[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (q.isRequired)
                        const Padding(
                          padding: EdgeInsets.only(top: 4, right: 4),
                          child: Text("*", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        ),
                      Expanded(
                        child: Text(
                          q.questionText,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (q.isAnswered) 
                          Row(
                            children: [
                              const Text("Status: ", style: TextStyle(fontSize: 12)),
                              Text(
                                q.selectedAnswer ?? (q.showOptions ? "Not Selected" : "Viewed"),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: q.selectedAnswer == 'No' ? Colors.red : Colors.green,
                                ),
                              ),
                            ],
                          )
                        else
                          const Text("Tap to answer", style: TextStyle(fontSize: 12, color: Colors.blue)),
                        if (q.comments != null && q.comments!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text("Comment: ${q.comments}", style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                          ),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProcessQuestionScreen(question: q),
                      ),
                    );
                    setState(() {}); 
                  },
                );
              },
            ),
          ),
          
          // 🔹 Score Card: Only show if section is required OR is complete (for non-required)
          if (isComplete || _isSectionRequired)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _isSectionRequired ? statusColor.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (_isSectionRequired ? statusColor : Colors.green).withOpacity(0.2), 
                        shape: BoxShape.circle
                      ),
                      child: Icon(
                        _isSectionRequired ? statusIcon : Icons.check_circle, 
                        color: _isSectionRequired ? statusColor : Colors.green, 
                        size: 36
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isSectionRequired ? statusText : "Section In Progress",
                            style: TextStyle(
                              color: _isSectionRequired ? statusColor : Colors.green, 
                              fontWeight: FontWeight.bold, 
                              fontSize: 18
                            ),
                          ),
                          if (_isSectionRequired)
                            Text(
                              "Total No Count: $_noCount",
                              style: TextStyle(color: statusColor.withOpacity(0.8), fontSize: 14),
                            )
                          else
                            const Text(
                              "Non-required section",
                              style: TextStyle(color: Colors.green, fontSize: 14),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
