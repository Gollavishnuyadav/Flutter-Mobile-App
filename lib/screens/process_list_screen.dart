import 'package:flutter/material.dart';
import '../models/process_question.dart';
import 'process_question_screen.dart';

class ProcessListScreen extends StatefulWidget {
  const ProcessListScreen({super.key});

  @override
  State<ProcessListScreen> createState() => _ProcessListScreenState();
}

class _ProcessListScreenState extends State<ProcessListScreen> {
  final List<ProcessQuestion> questions = [
    ProcessQuestion(
      id: 1,
      title: 'Properly logs into KIOSK',
      description: 'Ensure correct task is entered into KIOSK',
    ),
    ProcessQuestion(
      id: 2,
      title: 'Ensures trailer is ready for loading',
      description: 'Verify trailer inspection is completed',
    ),
    ProcessQuestion(
      id: 3,
      title: 'Ensures all driver equipment present',
      description: 'Confirm safety equipment available',
    ),
    ProcessQuestion(
      id: 4,
      title: 'Validates pallet build integrity',
      description: 'Check pallets stacked properly',
    ),
    ProcessQuestion(
      id: 5,
      title: 'Route trucks loaded correctly',
      description: 'Confirm truck routing alignment',
    ),
  ];

  int get completedCount => questions.where((q) => q.answered).length;
  int get totalScore => questions.fold(0, (sum, q) => sum + q.score);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9), // Set a light background
      appBar: AppBar(
        title: const Text('Process Observation'),
        centerTitle: true,
        elevation: 0, // Flat design
      ),
      body: Column(
        children: [
          // 🔹 Banner Image
          SizedBox(
            width: double.infinity,
            height: 150,
            child: Image.asset(
              'assets/Home_Logo.png', // Placeholder banner
              fit: BoxFit.cover,
            ),
          ),
          // 🔹 Progress Header Card
          // Container(
          //   width: double.infinity,
          //   padding: const EdgeInsets.all(16),
          //   margin: const EdgeInsets.all(16),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(12),
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.black.withOpacity(0.05),
          //         blurRadius: 10,
          //       ),
          //     ],
          //   ),
            // child: Column(
            //   crossAxisAlignment: CrossAxisAlignment.start,
            //   children: [
            //     Text(
            //       '$completedCount / ${questions.length} Questions Completed',
            //       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            //     ),
                // const SizedBox(height: 8),
                // LinearProgressIndicator(
                //   value: completedCount / questions.length,
                //   backgroundColor: Colors.grey.shade300,
                //   valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                //   minHeight: 8,
                // ),
                // const SizedBox(height: 8),
                // Text(
                //   'Score: $totalScore',
                //   style: const TextStyle(
                //     fontSize: 16,
                //     fontWeight: FontWeight.bold,
                //     color: Colors.green,
                //   ),
                // ),
          //     ],
          //   ),
          // ),

          // 🔹 Question List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final question = questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shadowColor: Colors.black.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    leading: CircleAvatar(
                      backgroundColor: question.answered
                          ? Colors.green
                          : Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      child: question.answered
                          ? const Icon(Icons.check)
                          : Text(
                              '${index + 1}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                    title: Text(question.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Tap to answer', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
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
