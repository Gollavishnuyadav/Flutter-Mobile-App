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
      internalColumnYesNo: 'field_12',
      internalColumnComments: 'field_13',
      answerToScore: 'No',
      scoringWeights: {'No': 1},
    ),
    TemplateQuestion(
      id: '2',
      formId: '1',
      sectionId: '1',
      questionText: 'Ensures trailer is ready for loading',
      description: 'Trailer is clean and no safety defects found',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      internalColumnYesNo: 'field_14',
      internalColumnComments: 'field_15',
      answerToScore: 'No',
      scoringWeights: {'No': 1},
    ),
    TemplateQuestion(
      id: '3',
      formId: '1',
      sectionId: '1',
      questionText: 'Ensures all driver equipment is loaded',
      description: 'Pallet Jack/Cool-lift charged, safety cones loaded, etc',
      options: ['Yes', 'No', 'N/A'],
      isRequired: true,
      showComments: true,
      internalColumnYesNo: 'field_16',
      internalColumnComments: 'field_17',
      answerToScore: 'No',
      scoringWeights: {'No': 1},
    ),
    TemplateQuestion(
      id: '4',
      formId: '1',
      sectionId: '1',
      questionText: 'Validates pallet build integrity',
      description: 'All pallets are built in a secure manner to avoid damage during transport',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      internalColumnYesNo: 'field_18',
      internalColumnComments: 'field_19',
      answerToScore: 'No',
      scoringWeights: {'No': 1},
    ),
    TemplateQuestion(
      id: '5',
      formId: '1',
      sectionId: '1',
      questionText: 'Route trucks loaded correctly',
      description: 'Coordinates live loading process so that all pallets are loaded in their correct position',
      options: ['Yes', 'No'],
      isRequired: true,
      showComments: true,
      internalColumnYesNo: 'field_20',
      internalColumnComments: 'field_21',
      answerToScore: 'No',
      scoringWeights: {'No': 1},
    ),
  ];

  int get completedCount => questions.where((q) => q.isAnswered).length;
  
  // 🔹 Calculate total score based on weights from field_9
  int get totalScore => questions.fold(0, (sum, q) => sum + (q.scoringWeights[q.selectedAnswer] ?? 0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: const Text('Process Observation'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // 🔹 Header Logo
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 20),
            width: double.infinity,
            child: Image.asset(
              'assets/Home_Logo.png',
              height: 80,
              fit: BoxFit.contain,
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
                  shadowColor: Colors.black.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    leading: CircleAvatar(
                      backgroundColor: question.isAnswered
                          ? Colors.green
                          : const Color(0xFFC00000),
                      foregroundColor: Colors.white,
                      child: question.isAnswered
                          ? const Icon(Icons.check)
                          : Text(
                              '${index + 1}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                    title: Text(
                      question.questionText, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (question.description.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 4),
                            child: Text(
                              question.description,
                              style: TextStyle(color: Colors.grey[600], fontSize: 13),
                            ),
                          ),
                        Text(
                          question.isAnswered 
                            ? 'Answered: ${question.selectedAnswer}'
                            : 'Tap to answer', 
                          style: TextStyle(
                            fontSize: 12, 
                            fontWeight: FontWeight.w500,
                            color: question.isAnswered ? Colors.green : Colors.blue,
                          )
                        ),
                      ],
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

          // 🔹 Save Button (Score Card equivalent)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Completed: $completedCount / ${questions.length}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Section Score: $totalScore",
                        style: TextStyle(
                          color: totalScore > 0 ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8A80),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(context, {
                          "completed": completedCount,
                          "total": questions.length,
                          "score": totalScore,
                          "questions": questions.map((q) => {
                            "id": int.tryParse(q.id) ?? 0,
                            "answer": q.selectedAnswer,
                            "comments": q.comments,
                          }).toList(),
                        });
                      },
                      child: const Text(
                        'Save Section', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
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