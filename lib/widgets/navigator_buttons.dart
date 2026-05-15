import 'package:flutter/material.dart';

class NavigationButtons extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool isLastStep;

  const NavigationButtons({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.onPrevious,
    required this.onNext,
    required this.isLastStep,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Bouton Précédent
          if (currentStep > 0)
            ElevatedButton(
              onPressed: onPrevious,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
              ),
              child: const Row(
                children: [
                  Icon(Icons.arrow_back, size: 16),
                  SizedBox(width: 5),
                  Text('Précédent', style: TextStyle(color: Colors.blueGrey),),
                ],
              ),
            )
          else
            const SizedBox(width: 100), // Pour garder l'espace

          // Bouton Suivant/Valider
          ElevatedButton(
            onPressed: onNext,
            child: Row(
              children: [
                Text(isLastStep ? 'Valider' : 'Suivant', style: TextStyle(color: Colors.blueGrey)),
                if (!isLastStep) ...[
                  const SizedBox(width: 5),
                  const Icon(Icons.arrow_forward, size: 16),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}