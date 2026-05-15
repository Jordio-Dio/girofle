import 'package:flutter/material.dart';
import '../controleurs/achat_controleur.dart';
import '../services/session_service.dart';
import 'page_ajout_achat.dart';
import 'page_detail_achat.dart';

class PageDashboardAchat extends StatefulWidget {
  final int idUtilisateur;
  const PageDashboardAchat({super.key, required this.idUtilisateur});

  @override
  State<PageDashboardAchat> createState() => _PageDashboardAchatState();
}

class _PageDashboardAchatState extends State<PageDashboardAchat> {
  final _ctrl = AchatControleur();

  List<Map<String, dynamic>> achats = [];
  double totalAchats = 0;
  double totalAvances = 0;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    achats = await _ctrl.listeAchats(widget.idUtilisateur);

    totalAchats = 0;
    totalAvances = 0;

    for (var a in achats) {
      totalAchats += (a["montantTotal"] as double);
      totalAvances += (a["montantAvance"] as double);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Achats"),
        backgroundColor: Colors.blue,
        elevation: 1,
      ),

      body: RefreshIndicator(
        onRefresh: _charger,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _card("Total Achats", "${formatMontant(totalAchats)} Ar", Icons.shopping_cart),
                const SizedBox(width: 12),
                _card("Avances", "${formatMontant(totalAvances)} Ar", Icons.attach_money),
              ],
            ),

            const SizedBox(height: 20),
            const Text("Historique des achats",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            ...achats.map((a) => _itemAchat(a)).toList(),
          ],
        ),
      ),

      /*
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () async {
          final ok = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PageAjoutAchat(idUtilisateur: widget.idUtilisateur),
            ),
          );

          if (ok == true) _charger();
        },
        child: const Icon(Icons.add),
      ),*/
    );
  }

  // --- STYLE DES CARTES ---
  Widget _card(String titre, String valeur, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0,3))
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 36, color: Colors.blue),
            const SizedBox(height: 6),
            Text(
              titre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- ELEMENT LISTE ACHAT ---
  Widget _itemAchat(Map<String, dynamic> a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        title: Text(
          a["nomCollecteur"] ?? "Collecteur",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        subtitle: Text("Produit : ${a["nomProduit"]}\n"
            "Avance : ${a["montantAvance"].toStringAsFixed(0)} Ar"),
        trailing: Text(
          "${a["quantite"]} kg",
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PageDetailAchat(idAchat: a["id"]),
            ),
          );
        },
      ),
    );
  }
}