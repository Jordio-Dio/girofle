import 'package:flutter/material.dart';
import '../donnees/dao/marche_dao.dart';
import '../donnees/dao/produit_dao.dart';
import '../donnees/dao/operateur_dao.dart';
import '../donnees/models/marche.dart';
import '../donnees/models/marche_produit.dart';

class PageAjoutMarche extends StatefulWidget {
  final int idUtilisateur;

  const PageAjoutMarche({super.key, required this.idUtilisateur});

  @override
  State<PageAjoutMarche> createState() => _PageAjoutMarcheState();
}

class _PageAjoutMarcheState extends State<PageAjoutMarche> {
  final _formKey = GlobalKey<FormState>();

  int? idOperateur;
  int? idProduit;

  String dateDebut = "";
  String? dateEcheance;

  String typeContrat = "simple";

  double montantAvance = 0.0;
  double quantite = 0.0;
  double prixUnitaire = 0.0;

  // Controllers
  final TextEditingController _dateDebutCtrl = TextEditingController();
  final TextEditingController _dateEcheanceCtrl = TextEditingController();

  List<Map<String, dynamic>> operateurs = [];
  List<Map<String, dynamic>> produits = [];

  @override
  void initState() {
    super.initState();
    chargerData();
  }

  Future<void> chargerData() async {
    final op = await OperateurDAO().getOperateurs();
    final pr = await ProduitDAO().getProduits();

    setState(() {
      operateurs = op;
      produits = pr;
    });
  }

  Future<void> _choisirDate(TextEditingController ctrl) async {
    DateTime now = DateTime.now();
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2090),
    );

    if (date != null) {
      ctrl.text = date.toIso8601String().substring(0, 10);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouveau marché"),
        backgroundColor: Colors.blue[700],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------------------
              // OPERATEUR
              // ------------------------------------------------------------
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: "Opérateur"),
                items: operateurs
                    .map(
                      (e) => DropdownMenuItem(
                        value: e["id"] as int,
                        child: Text(e["nom"]),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => idOperateur = v),
                validator: (v) =>
                    v == null ? "Veuillez choisir un opérateur" : null,
              ),

              const SizedBox(height: 12),

              // ------------------------------------------------------------
              // PRODUIT
              // ------------------------------------------------------------
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: "Produit"),
                items: produits
                    .map(
                      (e) => DropdownMenuItem(
                        value: e["id"] as int,
                        child: Text(e["nom"]),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => idProduit = v),
                validator: (v) =>
                    v == null ? "Veuillez choisir un produit" : null,
              ),

              const SizedBox(height: 12),

              // ------------------------------------------------------------
              // DATE DEBUT
              // ------------------------------------------------------------
              TextFormField(
                controller: _dateDebutCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Date de début",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: () => _choisirDate(_dateDebutCtrl),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ------------------------------------------------------------
              // DATE ECHEANCE (OPTIONNEL)
              // ------------------------------------------------------------
              // 📆 Date échéance (optionnelle)
              TextFormField(
                controller: _dateEcheanceCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Date d'échéance (optionnel)",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: () => _choisirDate(_dateEcheanceCtrl),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ------------------------------------------------------------
              // TYPE CONTRAT
              // ------------------------------------------------------------
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Type du contrat"),
                value: typeContrat,
                items: const [
                  DropdownMenuItem(value: "simple", child: Text("Simple")),
                  DropdownMenuItem(value: "contrat", child: Text("Contrat")),
                ],
                onChanged: (v) => setState(() => typeContrat = v!),
              ),

              const SizedBox(height: 12),

              // ------------------------------------------------------------
              // MONTANT AVANCE
              // ------------------------------------------------------------
              /*
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Montant avance (optionnel)",
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) => montantAvance = double.tryParse(v) ?? 0.0,
              ),*/

              const SizedBox(height: 12),

              // ------------------------------------------------------------
              // QUANTITE PRODUIT
              // ------------------------------------------------------------
              TextFormField(
                decoration: const InputDecoration(labelText: "Quantité (kg)"),
                keyboardType: TextInputType.number,
                onChanged: (v) => quantite = double.tryParse(v) ?? 0.0,
                validator: (v) => (double.tryParse(v ?? "") ?? 0) <= 0
                    ? "Quantité invalide"
                    : null,
              ),

              const SizedBox(height: 12),

              // ------------------------------------------------------------
              // PRIX UNITAIRE
              // ------------------------------------------------------------
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Prix unitaire (Ar)",
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) => prixUnitaire = double.tryParse(v) ?? 0.0,
                validator: (v) => (double.tryParse(v ?? "") ?? 0) <= 0
                    ? "Prix invalide"
                    : null,
              ),

              const SizedBox(height: 30),

              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                  ),
                  onPressed: _enregistrer,
                  child: const Text(
                    "Enregistrer",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    final marche = Marche(
      idUtilisateur: widget.idUtilisateur,
      idOperateur: idOperateur!,
      dateDebut: _dateDebutCtrl.text.trim(),
      dateEcheance: _dateEcheanceCtrl.text.trim(),
      typeContrat: typeContrat,
      montantAvance: montantAvance,
    );

    final marcheProduit = MarcheProduit(
      idProduit: idProduit!,
      quantite: quantite,
      prixUnitaire: prixUnitaire,
    );

    await MarcheDAO().insererMarcheComplet(marche, marcheProduit);

    Navigator.pop(context, true);
  }
}
