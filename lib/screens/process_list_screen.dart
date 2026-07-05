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
  int get totalScore => questions.where((q) => q.selectedAnswer == 'No').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: const Text('Process Observation'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 🔹 Banner Image
          SizedBox(
            width: double.infinity,
            height: 150,
            child: Image.asset(
              'assets/Home_Logo.png',
              fit: BoxFit.cover,
            ),
          ),

          // 🔹 Question List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final question = questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    leading: CircleAvatar(
                      backgroundColor: question.isAnswered
                          ? Colors.green
                          : Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      child: question.isAnswered
                          ? const Icon(Icons.check)
                          : Text(
                              '${index + 1}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                    title: Text(question.questionText, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      question.isAnswered 
                        ? (question.showOptions ? 'Answered: ${question.selectedAnswer}' : 'Commented')
                        : 'Tap to answer', 
                      style: TextStyle(
                        fontSize: 12, 
                        fontStyle: FontStyle.italic,
                        color: question.isAnswered ? Colors.green : Colors.grey,
                      )
                    ),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProcessQuestionScreen(question: question),
                        ),
                      );
                      setState(() {});
                    },
                  ),
                );
              },
            ),
          ),

          // 🔹 Save Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC00000),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  Navigator.pop(context, {
                    "completed": completedCount,
                    "total": questions.length,
                    "score": totalScore,
                    "questions": questions,
                  });
                },
                child: const Text('Save Process Section'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
