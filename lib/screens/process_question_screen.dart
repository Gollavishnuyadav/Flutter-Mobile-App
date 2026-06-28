import 'package:flutter/material.dart';
import '../models/process_question.dart';

class ProcessQuestionScreen extends StatefulWidget {
  final ProcessQuestion question;

  const ProcessQuestionScreen({super.key, required this.question});

  @override
  State<ProcessQuestionScreen> createState() =>
      _ProcessQuestionScreenState();
}

class _ProcessQuestionScreenState
    extends State<ProcessQuestionScreen> {

  String? selectedAnswer;
  final TextEditingController commentsController =
  TextEditingController();

  @override
  void initState() {
    super.initState();

    /// If already answered, preload values
    selectedAnswer = widget.question.answer;
    commentsController.text = widget.question.comments ?? '';
  }

  void saveAnswer() {
    if (selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Yes or No')),
      );
      return;
    }

    /// Update question object
    widget.question.answer = selectedAnswer;
    widget.question.comments = commentsController.text;
    widget.question.answered = true;

    /// Score logic
    if (selectedAnswer == "No") {
      widget.question.score = 1;
    } else {
      widget.question.score = 0;
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(' ')),
      //AppBar(title: const Text('Question Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            /// QUESTION TITLE
            Text(
              widget.question.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            /// DESCRIPTION
            Text(
              widget.question.description,
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 24),

            /// YES OPTION
            RadioListTile<String>(
              value: "Yes",
              groupValue: selectedAnswer,
              title: const Text("Yes"),
              onChanged: (value) {
                setState(() {
                  selectedAnswer = value;
                });
              },
            ),

            /// NO OPTION
            RadioListTile<String>(
              value: "No",
              groupValue: selectedAnswer,
              title: const Text("No"),
              onChanged: (value) {
                setState(() {
                  selectedAnswer = value;
                });
              },
            ),

            const SizedBox(height: 10),

            /// COMMENTS FIELD
            TextField(
              controller: commentsController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Comments (Optional)',
                // Apply the rounded capsule look here
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
                // Optional: Add padding so text doesn't hit the rounded edges
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
            ),
            const Spacer(),

            /// SAVE BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: saveAnswer,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}