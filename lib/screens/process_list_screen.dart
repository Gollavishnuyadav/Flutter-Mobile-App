import 'package:flutter/material.dart';
import '../models/form_models.dart';
import 'process_question_screen.dart';

class ProcessListScreen extends StatefulWidget {
  const ProcessListScreen({super.key});

  @override
  State<ProcessListScreen> createState() => _ProcessListScreenState();
}

class _ProcessListScreenState extends State<ProcessListScreen> {
  final List<TemplateQuestion> questions = [
    TemplateQuestion(
      id: '1',
      formId: '1',
      sectionId: '1',
      questionText: 'Properly logs into KIOSK',
      description: 'Ensure correct task is entered into KIOSK',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      showOptions: true,
      internalColumnYesNo: 'field_7',
      internalColumnComments: 'field_8',
    ),
    TemplateQuestion(
      id: '2',
      formId: '1',
      sectionId: '1',
      questionText: 'Ensures trailer is ready for loading',
      description: 'Verify trailer inspection is completed',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      showOptions: true,
      internalColumnYesNo: 'field_7',
      internalColumnComments: 'field_8',
    ),
    TemplateQuestion(
      id: '3',
      formId: '1',
      sectionId: '1',
      questionText: 'Ensures all driver equipment present',
      description: 'Confirm safety equipment available',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      showOptions: true,
      internalColumnYesNo: 'field_7',
      internalColumnComments: 'field_8',
    ),
    TemplateQuestion(
      id: '4',
      formId: '1',
      sectionId: '1',
      questionText: 'Validates pallet build integrity',
      description: 'Check pallets stacked properly',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      showOptions: true,
      internalColumnYesNo: 'field_7',
      internalColumnComments: 'field_8',
    ),
    TemplateQuestion(
      id: '5',
      formId: '1',
      sectionId: '1',
      questionText: 'Route trucks loaded correctly',
      description: 'Confirm truck routing alignment',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      showOptions: true,
      internalColumnYesNo: 'field_7',
      internalColumnComments: 'field_8',
    ),
  ];

  int get completedCount => questions.where((q) => q.isAnswered).length;
  int get noCount => questions.where((q) => q.selectedAnswer == 'No').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: const Text('Process Observation', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 🔹 Banner Image
          SizedBox(
            width: double.infinity,
            height: 140,
            child: Image.asset(
              'assets/Home_Logo.png',
              fit: BoxFit.contain,
            ),
          ),

          // 🔹 Question List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final question = questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    leading: CircleAvatar(
                      backgroundColor: question.isAnswered ? Colors.green : Colors.grey[200],
                      foregroundColor: question.isAnswered ? Colors.white : Colors.black87,
                      child: question.isAnswered
                          ? const Icon(Icons.check, size: 20)
                          : Text('${index + 1}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                    title: Row(
                      children: [
                        if (question.isRequired)
                          const Text("* ", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        Expanded(child: Text(question.questionText, style: const TextStyle(fontWeight: FontWeight.w600))),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        question.isAnswered 
                          ? (question.showOptions ? 'Answer: ${question.selectedAnswer}' : 'Commented')
                          : 'Tap to answer', 
                        style: TextStyle(
                          fontSize: 12, 
                          color: question.isAnswered ? Colors.green[700] : Colors.grey[600],
                          fontStyle: question.isAnswered ? FontStyle.normal : FontStyle.italic,
                        )
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProcessQuestionScreen(question: question),
                        ),
                      );
                      setState(() {}); // Refresh score calculation
                    },
                  ),
                );
              },
            ),
          ),

          // 🔹 Dynamic Score Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: noCount > 0 ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        noCount > 0 ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                        color: noCount > 0 ? Colors.red : Colors.green,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            noCount > 2 ? "Needs Improvement" : (noCount > 0 ? "Satisfactory" : "Meets Expectations"),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: noCount > 0 ? Colors.red[700] : Colors.green[700],
                            ),
                          ),
                          Text(
                            "Total No Count: $noCount | Completed: $completedCount/${questions.length}",
                            style: TextStyle(color: Colors.grey[600], fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC00000),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.pop(context, {
                        "completed": completedCount,
                        "total": questions.length,
                        "score": noCount,
                        "questions": questions,
                      });
                    },
                    child: const Text('Save & Back', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
