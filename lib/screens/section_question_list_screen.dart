import 'package:flutter/material.dart';
import '../models/form_models.dart';

class SectionQuestionListScreen extends StatefulWidget {
  final List<FormSection> allSections;
  final int initialSectionIndex;
  final List<TemplateQuestion> allQuestions;
  final VoidCallback? onStateChanged;

  const SectionQuestionListScreen({
    super.key,
    required this.allSections,
    required this.initialSectionIndex,
    required this.allQuestions,
    this.onStateChanged,
  });

  @override
  State<SectionQuestionListScreen> createState() => _SectionQuestionListScreenState();
}

class _SectionQuestionListScreenState extends State<SectionQuestionListScreen> {
  late int _currentSectionIndex;
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _currentSectionIndex = widget.initialSectionIndex;
  }

  FormSection get _currentSection => widget.allSections[_currentSectionIndex];
  List<TemplateQuestion> get _currentQuestions => widget.allQuestions.where((q) => q.sectionId == _currentSection.sectionId).toList();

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
      _controllers[q.id]!.addListener(() {
        q.comments = _controllers[q.id]!.text;
        if (q.options.isEmpty) q.isAnswered = q.comments!.isNotEmpty;
        if (widget.onStateChanged != null) widget.onStateChanged!();
      });
    }
    return _controllers[q.id]!;
  }

  @override
  Widget build(BuildContext context) {
    int totalQuestions = widget.allQuestions.length;
    int answeredCount = widget.allQuestions.where((q) => q.isAnswered).length;
    int yesCount = widget.allQuestions.where((q) => q.selectedAnswer == 'Yes').length;
    int noCount = widget.allQuestions.where((q) => q.selectedAnswer == 'No').length;
    int naCount = widget.allQuestions.where((q) => q.selectedAnswer == 'N/A').length;
    int remaining = totalQuestions - answeredCount;
    double progressPercent = totalQuestions > 0 ? answeredCount / totalQuestions : 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Column(
          children: [
            Text(_currentSection.sectionName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
            const Text("Process Inspection", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.normal)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.save_outlined, color: Color(0xFFFF8A80)),
          ),
          const Center(child: Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: Text("Save", style: TextStyle(color: Color(0xFFFF8A80), fontWeight: FontWeight.bold)),
          )),
        ],
      ),
      body: Column(
        children: [
          _buildProgressHeader(answeredCount, totalQuestions, progressPercent),
          _buildStatsRow(yesCount, noCount, naCount, remaining),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _currentQuestions.length,
              itemBuilder: (context, index) {
                final q = _currentQuestions[index];
                int globalIndex = widget.allQuestions.indexOf(q) + 1;
                return _buildInlineQuestionCard(q, globalIndex);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildProgressHeader(int answered, int total, double percent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Progress", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "$answered ", 
                      style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 20, fontWeight: FontWeight.bold)
                    ),
                    TextSpan(
                      text: "of $total", 
                      style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF8A80)),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text("${(percent * 100).toInt()}%", style: const TextStyle(color: Color(0xFFFF8A80), fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(int yes, int no, int na, int remaining) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _buildStatItem(Icons.check_circle, "Yes", yes, Colors.green),
          _buildStatItem(Icons.cancel, "No", no, Colors.red),
          _buildStatItem(Icons.remove_circle, "N/A", na, Colors.grey),
          _buildStatItem(Icons.access_time_filled, "Remaining", remaining, Colors.grey),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, int count, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[100]!),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 14),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    label, 
                    style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold), 
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text("$count", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    bool hasPrevious = _currentSectionIndex > 0;
    bool hasNext = _currentSectionIndex < widget.allSections.length - 1;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (hasPrevious)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _currentSectionIndex--);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Previous"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0D47A1),
                    side: const BorderSide(color: Color(0xFF0D47A1)),
                    minimumSize: const Size(0, 54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
            if (hasPrevious) const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (hasNext) {
                    setState(() => _currentSectionIndex++);
                  } else {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(hasNext ? "Next" : "Finish"),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineQuestionCard(TemplateQuestion q, int index) {
    bool isCommentOnly = q.options.isEmpty;
    bool shouldShowCommentBox = q.showComments || isCommentOnly || q.selectedAnswer == 'No';

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.questionText,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87, height: 1.3),
          ),
          if (q.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                q.description,
                style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.4),
              ),
            ),
          const SizedBox(height: 16),
          const Text("* Select an option", style: TextStyle(color: Color(0xFFFF8A80), fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          if (!isCommentOnly)
            Row(
              children: q.options.map((opt) => Expanded(child: _buildAnswerOption(q, opt))).toList(),
            ),
          
          if (shouldShowCommentBox) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            TextField(
              controller: _getController(q),
              maxLines: 3,
              maxLength: 250,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Write a comment...',
                hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                counterText: "${_getController(q).text.length}/250",
                counterStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
              ),
              onChanged: (value) => setState(() {}),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerOption(TemplateQuestion q, String option) {
    bool isSelected = q.selectedAnswer == option;
    Color color;
    IconData icon;
    
    if (option == 'Yes') {
      color = Colors.green;
      icon = Icons.check_circle;
    } else if (option == 'No') {
      color = Colors.red;
      icon = Icons.cancel;
    } else {
      color = Colors.grey;
      icon = Icons.remove_circle_outline;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          q.selectedAnswer = option;
          q.isAnswered = true;
        });
        if (widget.onStateChanged != null) widget.onStateChanged!();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 2),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : const Color(0xFFEEEEEE)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isSelected ? icon : Icons.circle_outlined, 
                 color: isSelected ? color : color.withOpacity(0.5), 
                 size: 16),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  color: isSelected ? color : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
