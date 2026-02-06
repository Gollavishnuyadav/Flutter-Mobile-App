import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.userProfile;

    return Scaffold(
      appBar: AppBar(
        leading:Image.network('https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR9VYuOKHE-2ErHhWJvmyhho1C21DiOg2Rv-z71YuU5TUNnH8RR93WiwPLSa-hiqMWqnFQ&usqp=CAU'),
        title: const Text('Hom'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authService.logout();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (user != null)
              Text(
                user['displayName'] ?? 'User',
                style: const TextStyle(fontSize: 20),
              ),
            if (user != null && user['mail'] != null)
              Text(
                user['mail'],
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}
