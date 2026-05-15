import 'package:flutter/material.dart';
import '../../donnees/dao/achat_dao.dart';
import '../../donnees/dao/mouvement_dao.dart';
import '../services/base_de_donnees.dart';

class PageDetailAchat extends StatefulWidget {
  final int idAchat;

  const PageDetailAchat({super.key, required this.idAchat});

  @override
  State<PageDetailAchat> createState() => _PageDetailAchatState();
}

class _PageDetailAchatState extends State<PageDetailAchat> {
  final AchatDAO _achatDAO = AchatDAO();
  final MouvementDAO _mouvementDAO = MouvementDAO();

  Map<String, dynamic>? _achat;
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerDetails();
  }

  Future<void> _chargerDetails() async {
    final data = await _achatDAO.getAchatById(widget.idAchat);
    setState(() {
      _achat = data;
      _chargement = false;
    });
  }

  // --------------------------------------------------------
  // 🔄 MODIFIER ACHAT
  // --------------------------------------------------------
  void _modifierAchat() {
    if (_achat == null) return;

    TextEditingController qteCtrl =
    TextEditingController(text: _achat!["quantite"].toString());
    TextEditingController prixCtrl =
    TextEditingController(text: _achat!["prixUnitaire"].toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier l'achat"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qteCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantité (Kg)"),
            ),
            TextField(
              controller: prixCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Prix unitaire"),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () async {
              final nouvelleQte = double.tryParse(qteCtrl.text) ?? 0;
              final nouveauPrix = double.tryParse(prixCtrl.text) ?? 0;

              final total = nouvelleQte * nouveauPrix;

              await _achatDAO.mettreAJour(_achat!["id"], {
                "quantite": nouvelleQte,
                "prixUnitaire": nouveauPrix,
                "montantTotal": total,
              });

              Navigator.pop(context);
              await _chargerDetails();
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------
  // ✅ CLÔTURER ACHAT = créer mouvement + mettre solde à jour
  // --------------------------------------------------------
  Future<void> _cloturerAchat() async {
    if (_achat == null) return;

    final idUtilisateur = _achat!["idUtilisateur"];
    final idCollecteur = _achat!["idCollecteur"];
    final idProduit = _achat!["idProduit"];
    final montant = _achat!["montantTotal"] * 1.0;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Clôturer l'achat"),
        content: Text(
          "Confirmer la clôture de cet achat d’un montant de $montant Ar ?",
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final db = await BaseDeDonnees.instance.base;

              await db.transaction((txn) async {
                // mouvement de type "achat"
                await _mouvementDAO.enregistrerAvecTxn(
                  txn,
                  idUtilisateur: idUtilisateur,
                  idCollecteur: idCollecteur,
                  idProduit: idProduit,
                  type: "achat",
                  montant: montant,
                );
              });

              Navigator.pop(context, true); // rafraîchir dashboard
            },
            child: const Text("Confirmer"),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------
  // 🎨 WIDGET CARTE DÉTAIL
  // --------------------------------------------------------
  Widget _ligne(String label, String valeur) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text(valeur,
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // --------------------------------------------------------
  // 🔵 UI PRINCIPALE
  // --------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_achat == null) {
      return const Scaffold(
        body: Center(child: Text("Achat introuvable")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Détail de l'achat"),
        backgroundColor: Colors.green,
      ),

      // --------------------------------------------------------
      // 📄 CONTENU
      // --------------------------------------------------------
      body: RefreshIndicator(
        onRefresh: _chargerDetails,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ligne("Collecteur", _achat!["nomCollecteur"] ?? ""),
            _ligne("Produit", _achat!["nomProduit"] ?? ""),
            _ligne("Quantité (Kg)", "${_achat!["quantite"]}"),
            _ligne("Prix unitaire", "${_achat!["prixUnitaire"]} Ar"),
            _ligne("Total", "${_achat!["montantTotal"]} Ar"),
            _ligne("Date", _achat!["date"]),
          ],
        ),
      ),

      // --------------------------------------------------------
      // 🔘 BOUTONS FLOATANTS
      // --------------------------------------------------------
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: "modifier",
            onPressed: _modifierAchat,
            backgroundColor: Colors.blue,
            label: const Text("Modifier"),
            icon: const Icon(Icons.edit),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: "cloturer",
            onPressed: _cloturerAchat,
            backgroundColor: Colors.green,
            label: const Text("Clôturer"),
            icon: const Icon(Icons.check_circle),
          ),
        ],
      ),
    );
  }
}
