import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class PageDashboardAchat extends StatefulWidget {
  final int idUtilisateur;
  const PageDashboardAchat({super.key, required this.idUtilisateur});

  @override
  State<PageDashboardAchat> createState() => _PageDashboardAchatState();
}

class _PageDashboardAchatState extends State<PageDashboardAchat> {
  double totalPrixAchat = 0;
  double totalQuantite = 0;

  @override
  void initState() {
    super.initState();
    _chargerStatistiques();
  }

  Future<void> _chargerStatistiques() async {
    final db = await BaseDeDonnees.instance.base;

    // total montant et nombre d’achats
    final result = await db.rawQuery('''
      SELECT 
        IFNULL(SUM(montant),0) AS total,
        COUNT(id) AS nombre
      FROM mouvements
      WHERE type = "ACHAT" AND idUtilisateur = ?
    ''', [widget.idUtilisateur]);

    if (result.isNotEmpty) {
      setState(() {
        totalPrixAchat = (result.first['total'] as num).toDouble();
        totalQuantite = (result.first['nombre'] as num).toDouble();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bleu = const Color(0xFF1565C0);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: bleu,
        elevation: 0,
        title: const Text("Achats", style: TextStyle(color: Colors.white)),
        actions: const [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.blueAccent),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: bleu,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: bleu,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.attach_money),
                  label: const Text("Prix d'achats"),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: bleu,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.history),
                  label: const Text("Historique"),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 📊 Cartes statistiques
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                _carteStatistique(
                    "Montant total d’achats", "$totalPrixAchat Ar", bleu),
                const SizedBox(height: 10),
                _carteStatistique(
                    "Nombre d’achats enregistrés", "$totalQuantite", bleu),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _carteStatistique(String titre, String valeur, Color couleur) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titre,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Text(
            valeur,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: couleur,
            ),
          ),
        ],
      ),
    );
  }
}