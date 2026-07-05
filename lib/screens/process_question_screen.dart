import 'package:flutter/material.dart';
import '../models/form_models.dart';

class ProcessQuestionScreen extends StatefulWidget {
  final TemplateQuestion question;

  const ProcessQuestionScreen({super.key, required this.question});

  @override
  State<ProcessQuestionScreen> createState() => _ProcessQuestionScreenState();
}

class _ProcessQuestionScreenState extends State<ProcessQuestionScreen> {
  String? selectedAnswer;
  final TextEditingController commentsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Preload existing answers
    selectedAnswer = widget.question.selectedAnswer;
    commentsController.text = widget.question.comments ?? '';
  }

  void saveAnswer() {
    // field_12: Required validation
    // Only require selection if options are actually shown (field_15) and available (field_5)
    if (widget.question.showOptions &&
        widget.question.options.isNotEmpty &&
        widget.question.isRequired &&
        selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This question is required. Please select an option.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Update the question object directly
    setState(() {
      widget.question.selectedAnswer = selectedAnswer;
      widget.question.comments = commentsController.text;
      widget.question.isAnswered = true;
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Show comment box if field_6 is true OR if field_5 (options) is empty
    bool shouldShowComments = widget.question.showComments || widget.question.options.isEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Question Details', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/Home_Logo.png',
                height: 100,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            
            // Question Text
            Text(
              widget.question.questionText,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            // Required Indicator (field_12)
            if (widget.question.isRequired)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  "* Required",
                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),

            const SizedBox(height: 12),
            
            // Description
            if (widget.question.description.isNotEmpty)
              Text(
                widget.question.description,
                style: TextStyle(color: Colors.grey[600], fontSize: 15),
              ),
            
            const SizedBox(height: 30),

            // Option selection (field_15 + dynamic options from field_5)
            if (widget.question.showOptions && widget.question.options.isNotEmpty) ...[
              const Text("Observation:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...widget.question.options.map((option) => _buildOptionTile(option)).toList(),
              const SizedBox(height: 20),
            ],

            // Comment Box (field_6 or fallback if field_5 is empty)
            if (shouldShowComments) ...[
              const Text("Comments:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              TextField(
                controller: commentsController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter your comments here...',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.0),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.0),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 40),
            
            // Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveAnswer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC00000),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'Save Answer',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(String value) {
    bool isSelected = selectedAnswer == value;
    return GestureDetector(
      onTap: () => setState(() => selectedAnswer = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFC00000).withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFC00000) : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? const Color(0xFFC00000) : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFFC00000) : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
