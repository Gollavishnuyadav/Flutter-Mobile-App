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
    selectedAnswer = widget.question.selectedAnswer;
    commentsController.text = widget.question.comments ?? '';
  }

  void saveAnswer() {
    // Validation: Require answer if options exist
    if (widget.question.options.isNotEmpty && widget.question.isRequired && selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an answer before saving.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      widget.question.selectedAnswer = selectedAnswer;
      widget.question.comments = commentsController.text;
      widget.question.isAnswered = (selectedAnswer != null || commentsController.text.isNotEmpty);
    });

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    bool isCommentOnly = widget.question.options.isEmpty;
    bool shouldShowComments = widget.question.showComments || isCommentOnly;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.grey),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Image.asset('assets/Home_Logo.png', height: 60),
                        const SizedBox(width: 40),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  const Text("Question Details", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                  
                  const SizedBox(height: 30),
                  const Text("Question", style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                    widget.question.questionText,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.3),
                  ),

                  // 🔹 DESCRIPTION (field_4)
                  if (widget.question.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.blueGrey[50], borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        widget.question.description,
                        style: TextStyle(fontSize: 14, color: Colors.blueGrey[800], height: 1.4, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 20),
                  
                  if (!isCommentOnly) ...[
                    const Text("Answer", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ...widget.question.options.map((option) => _buildSelectionItem(option)).toList(),
                  ],

                  if (shouldShowComments) ...[
                    const SizedBox(height: 24),
                    Text(
                      isCommentOnly ? "Details" : "Comments", 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: commentsController,
                      maxLines: isCommentOnly ? 5 : 3,
                      decoration: InputDecoration(
                        hintText: isCommentOnly ? 'Enter text here...' : 'Add any additional notes...',
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                  const SizedBox(height: 120),
                ],
              ),
            ),
            
            // Bottom Save Button
            Positioned(
              bottom: 25, left: 20, right: 20,
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: saveAnswer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF8A80),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text('Save Answer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton(
                    backgroundColor: Colors.indigo[400],
                    child: const Icon(Icons.home, color: Colors.white),
                    onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionItem(String value) {
    bool isSelected = selectedAnswer == value;
    return GestureDetector(
      onTap: () => setState(() => selectedAnswer = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green.withOpacity(0.05) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: isSelected ? Colors.green : Colors.transparent, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? Colors.green : Colors.grey[300],
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
