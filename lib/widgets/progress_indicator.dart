import 'package:flutter/material.dart';

class RegisterProgressIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const RegisterProgressIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /*Text(
          'Etape ${currentStep + 1}/${totalSteps}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),*/
        const SizedBox(height: 10),
        Row(
          children: List.generate(totalSteps, (index) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 4,
                decoration: BoxDecoration(
                  color: index <= currentStep ? Colors.blue : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        )
      ],
    );
  }

}