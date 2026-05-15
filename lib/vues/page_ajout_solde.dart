import 'package:flutter/material.dart';
import '../controleurs/mouvement_controleur.dart';

class PageAjoutSolde extends StatefulWidget {
  final int idUtilisateur;

  const PageAjoutSolde({super.key, required this.idUtilisateur});

  @override
  State<PageAjoutSolde> createState() => _PageAjoutSoldeState();
}

class _PageAjoutSoldeState extends State<PageAjoutSolde> {
  final _ctrl = MouvementControleur();

  double montant = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter au solde"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: TextFormField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Montant ajouté"),
                onChanged: (v) => montant = double.tryParse(v) ?? 0,
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () async {
                await _ctrl.ajouterSolde(idUtilisateur: widget.idUtilisateur, montant: montant);
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text("Valider", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
