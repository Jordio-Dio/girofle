import 'package:flutter/material.dart';

class PageAccueil extends StatelessWidget {
  final int idUtilisateur;

  const PageAccueil({super.key, required this.idUtilisateur});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: _buildDashboard(context),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tableau de bord principal",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
          ),
          const SizedBox(height: 20),
          // 🟦 Exemple de cartes :
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCard("Collecteurs", "12", Icons.people, Colors.blue.shade700),
              _buildCard("Solde total", "4 500 000 Ar", Icons.account_balance, Colors.indigo),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCard("Avances", "350 000 Ar", Icons.trending_up, Colors.blueAccent),
              _buildCard("Bénéfices", "120 000 Ar", Icons.attach_money, Colors.teal),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String titre, String valeur, IconData icone, Color couleur) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6.0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: couleur,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: couleur.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            Icon(icone, color: Colors.white, size: 36),
            const SizedBox(height: 8),
            Text(titre, style: const TextStyle(color: Colors.white, fontSize: 14)),
            const SizedBox(height: 4),
            Text(valeur, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
