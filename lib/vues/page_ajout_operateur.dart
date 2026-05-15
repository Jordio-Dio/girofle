/*import 'package:flutter/material.dart';
import '../controleurs/operateur_controleur.dart';
import '../donnees/models/operateur.dart';

class PageAjoutOperateur extends StatefulWidget {
  final int idUtilisateur;
  const PageAjoutOperateur({super.key, required this.idUtilisateur});

  @override
  State<PageAjoutOperateur> createState() => _PageAjoutOperateurState();
}

class _PageAjoutOperateurState extends State<PageAjoutOperateur> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();


  final _controleur = OperateurControleur();

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    final o = Operateur(
      nom: _nomCtrl.text.trim(),
      telephone: _telCtrl.text.trim(),

    );
    await _controleur.inserer(o);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final bleu = const Color(0xFF1565C0);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouvel opérateur"),
        backgroundColor: bleu,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(labelText: "Nom de l’opérateur"),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              TextFormField(
                controller: _telCtrl,
                decoration: const InputDecoration(labelText: "Téléphone"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: bleu,
                    minimumSize: const Size(double.infinity, 48)),
                onPressed: _enregistrer,
                child: const Text("Enregistrer"),
              )
            ],
          ),
        ),
      ),
    );
  }
}*/

import 'package:flutter/material.dart';
import '../controleurs/operateur_controleur.dart';
import '../controleurs/produit_controleur.dart';
import '../controleurs/abonnement_controleur.dart';
import '../donnees/models/operateur.dart';
import '../donnees/models/produit.dart';

class PageAjoutOperateur extends StatefulWidget {
  final int idUtilisateur;
  const PageAjoutOperateur({super.key, required this.idUtilisateur});

  @override
  State<PageAjoutOperateur> createState() => _PageAjoutOperateurState();
}

class _PageAjoutOperateurState extends State<PageAjoutOperateur> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();

  final _operateurCtrl = OperateurControleur();
  final _produitCtrl = ProduitControleur();
  final _abonnementCtrl = AbonnementControleur();

  List<Produit> _produits = [];
  Produit? _produitSelectionne;

  @override
  void initState() {
    super.initState();
    _chargerProduits();
  }

  Future<void> _chargerProduits() async {
    // Vérifie si la table produits est vide
    var produits = await _produitCtrl.listerTous();
    if (produits.isEmpty) {
      // insère Girofle par défaut
      final girofle = Produit(nom: "Girofle", prixAchat: 0, prixVente: 0);
      await _produitCtrl.inserer(girofle);
      produits = await _produitCtrl.listerTous();
    }
    setState(() {
      _produits = produits;
      _produitSelectionne = produits.first;
    });
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    final operateur = Operateur(
      nom: _nomCtrl.text.trim(),
      telephone: _telCtrl.text.trim(),
    );

    // 1️⃣ Ajout de l’opérateur
    final idOp = await _operateurCtrl.inserer(operateur);

    // 2️⃣ Lier opérateur + utilisateur + produit
    if (_produitSelectionne != null) {
      await _abonnementCtrl.abonner(
        widget.idUtilisateur,
        idOp,
        idProduit: _produitSelectionne!.id!,
      );
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final bleu = const Color(0xFF1565C0);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouvel opérateur"),
        backgroundColor: bleu,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: "Nom de l’opérateur",
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              TextFormField(
                controller: _telCtrl,
                decoration: const InputDecoration(labelText: "Téléphone"),
              ),
              const SizedBox(height: 20),

              // 🔽 Sélection du produit
              DropdownButtonFormField<Produit>(
                value: _produitSelectionne,
                items: _produits
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.nom)))
                    .toList(),
                onChanged: (value) =>
                    setState(() => _produitSelectionne = value),
                decoration: const InputDecoration(labelText: "Produit associé"),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: bleu,
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: _enregistrer,
                child: const Text("Enregistrer"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
