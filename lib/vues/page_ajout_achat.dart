import 'package:diolin/donnees/dao/mouvement_dao.dart';
import 'package:flutter/material.dart';
import '../donnees/dao/collecteur_dao.dart';
import '../donnees/dao/produit_dao.dart';
import '../donnees/dao/achat_dao.dart';
import '../donnees/models/achat.dart';


String formatMontant(double montant) {
  final str = montant.toStringAsFixed(0);
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i != 0 && (str.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(str[i]);
  }
  return buffer.toString();
}

class PageAjoutAchat extends StatefulWidget {
  final int idUtilisateur;

  const PageAjoutAchat({super.key, required this.idUtilisateur});

  @override
  State<PageAjoutAchat> createState() => _PageAjoutAchatState();
}

class _PageAjoutAchatState extends State<PageAjoutAchat> {
  final _collecteurDao = CollecteurDAO();
  final _produitDao = ProduitDAO();
  final _achatDao = AchatDAO();
  final _mouvementDAO = MouvementDAO();

  List<Map<String, dynamic>> collecteurs = [];
  List<Map<String, dynamic>> produits = [];

  int? idCollecteur;
  int? idProduit;

  double quantite = 0;
  double prixUnitaire = 0;
  double avance = 0;
  double total = 0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _chargerListes();
  }

  Future<void> _chargerListes() async {
    collecteurs = await _collecteurDao.getCollecteursUtilisateur(
      widget.idUtilisateur,
    );
    produits = await _produitDao.getAllProduits();

    setState(() => loading = false);
  }

  void _calculerTotal() {
    setState(() {
      total = quantite * prixUnitaire;
    });
  }

  Future<void> _enregistrer() async {
    if (idCollecteur == null || idProduit == null || quantite <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Remplissez correctement le formulaire")),
      );
      return;
    }


    // ⛔ Vérification solde insuffisant
    final soldeActuel = await _mouvementDAO.getSoldeActuel(widget.idUtilisateur);

    if (total > soldeActuel) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Solde insuffisant"),
          content: Text(
            "Vous ne pouvez pas effectuer cet achat car votre solde est insuffisant.\n\n"
                "Montant de l'achat : $total Ar\n"
                "Votre solde actuel : $soldeActuel Ar",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            )
          ],
        ),
      );
      return;
    }


    final achat = Achat(
      idUtilisateur: widget.idUtilisateur,
      idCollecteur: idCollecteur!,
      idProduit: idProduit!,
      quantite: quantite,
      prixUnitaire: prixUnitaire,
      montantAvance: avance,
      montantTotal: total,
      date: DateTime.now().toIso8601String(),
      statut: "en cours",
    );

    //await _achatDao.inserer(achat.enMap());
    final id = await AchatDAO().enregistrerAchatComplet(achat: achat);

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouvel achat"),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _cardSection(
              "Collecteur",
              DropdownButtonFormField<int>(
                decoration: _decor(),
                items: collecteurs.map<DropdownMenuItem<int>>((c) {
                  return DropdownMenuItem(
                    value: c["id"],
                    child: Text(c["nom"]),
                  );
                }).toList(),
                onChanged: (v) => idCollecteur = v,
              ),
            ),

            const SizedBox(height: 16),

            _cardSection(
              "Produit",
              DropdownButtonFormField<int>(
                decoration: _decor(),
                items: produits.map<DropdownMenuItem<int>>((p) {
                  return DropdownMenuItem(
                    value: p["id"],
                    child: Text(p["nom"]),
                  );
                }).toList(),
                onChanged: (v) => idProduit = v,
              ),
            ),

            const SizedBox(height: 16),

            _cardSection(
              "Quantité (kg)",
              TextFormField(
                decoration: _decor(),
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  setState(() {
                    quantite = double.tryParse(v) ?? 0;
                    _calculerTotal();
                  });
                },
              ),
            ),

            const SizedBox(height: 16),

            _cardSection(
              "Prix unitaire (Ar)",
              TextFormField(
                decoration: _decor(),
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  setState(() {
                    prixUnitaire = double.tryParse(v) ?? 0;
                    _calculerTotal();
                  });
                },
              ),
            ),

            const SizedBox(height: 16),

            _cardSection(
              "Avance au collecteur (Ar)",
              TextFormField(
                decoration: _decor(),
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  avance = double.tryParse(v) ?? 0;
                },
              ),
            ),

            const SizedBox(height: 20),

            _cardTotal(),

            const SizedBox(height: 25),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _enregistrer,
              child: const Text(
                "Enregistrer l’achat",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decor() {
    return InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _cardSection(String titre, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _cardTotal() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _box(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Total :",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            "${formatMontant(total)}  Ar",
            style: const TextStyle(
              fontSize: 18,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _box() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
      ],
    );
  }
}
