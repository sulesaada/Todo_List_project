import 'package:flutter/material.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display your asset image
            Image.asset(
              'assets/todo.jpg',
              width: 200,
              height: 200,
            ),
            const SizedBox(height: 30),
            // A nice progress indicator
            const CircularProgressIndicator(
              color: Colors.orangeAccent,
            ),
            const SizedBox(height: 20),
            const Text(
              "Initializing Database...",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}