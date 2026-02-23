import 'package:flutter/material.dart';

class CheckerLeadFormScreen extends StatelessWidget {
  const CheckerLeadFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER IMAGE
            Padding(
              padding: const EdgeInsets.all(16),
              child: Image.asset(
                'assets/Home_Logo.png',
                height: 80,
                fit: BoxFit.contain,
              ),
            ),

            // TITLE
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Checker Lead',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
