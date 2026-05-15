import 'package:flutter/material.dart';

class RegisterCard extends StatelessWidget {
  final Widget child;
  final String title;

  const RegisterCard({
    super.key,
    required this.child,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey
                ),
              ),
              const SizedBox(height: 20),
              child,
            ],
          ),
        )
      ),
    );
  }
}