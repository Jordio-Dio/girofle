// lib/vues/page_dashboard_marche.dart
import 'package:diolin/controleurs/abonnement_controleur.dart';
import 'package:diolin/controleurs/marche_controleur.dart';
import 'package:diolin/controleurs/marche_produit_controleur.dart';
import 'package:diolin/donnees/dao/abonnement_dao.dart';
import 'package:diolin/vues/page_operateurs.dart';
import 'package:flutter/material.dart';
import '../donnees/models/marche.dart';
import 'page_ajout_marche.dart';

class PageDashboardMarche extends StatefulWidget {
  final int idUtilisateur;

  const PageDashboardMarche({super.key, required this.idUtilisateur});

  @override
  State<PageDashboardMarche> createState() => _PageDashboardMarcheState();
}

class _PageDashboardMarcheState extends State<PageDashboardMarche> {
  final Color bleuFonce = const Color(0xFF1565C0);
  final Color bleuClair = const Color(0xFF42A5F5);

  final _marcheCtrl = MarcheControleur();
  final _marcheProduitCtrl = MarcheProduitControleur();
  final _abonnementCtrl = AbonnementControleur();

  // les DAO
  final _abonnementDAO = AbonnementDAO();

  int totalMarches = 0;
  double totalMontant = 0;
  double totalKg = 0;

  int _totalOperateurs = 0;
  double totalAvances = 0;
  double prixAchat = 0;

  static const bleu = Color(0xFF1565C0);

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() => _loading = true);
    try {
      final marches = await _marcheCtrl.listerPourUtilisateur(widget.idUtilisateur);
      final tKg = await _marcheProduitCtrl.totalQuantitePourUtilisateur(widget.idUtilisateur);
      final tMontant = await _marcheProduitCtrl.totalMontantPourUtilisateur(widget.idUtilisateur);

      final tOp = await _abonnementCtrl.compterOperateursPourUtilisateur(widget.idUtilisateur);

      setState(() {
        _totalOperateurs = tOp;
        totalAvances = 0;
        prixAchat = 0;
        totalMarches = marches.length;
        totalKg = tKg;
        totalMontant = tMontant;
      });
    } catch (e) {
      debugPrint("Erreur _chargerDonnees PageDashboardMarche: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> ajouterMarche() async {
    final ajoute = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PageAjoutMarche(idUtilisateur: widget.idUtilisateur),
      ),
    );

    if (ajoute == true) {
      await _chargerDonnees();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tableau des Marchés", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: bleuFonce,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _chargerDonnees),
        ],
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      floatingActionButton: FloatingActionButton(
        backgroundColor: bleuFonce,
        onPressed: ajouterMarche,
        child: const Icon(Icons.add_shopping_cart),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _chargerDonnees,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // header cards row
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PageOperateurs(idUtilisateur: widget.idUtilisateur),
                          ),
                        );
                      },
                      child: _buildCard("Opérateurs", "$_totalOperateurs", Icons.people_alt),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _buildCard("Avances en cours", "${totalAvances.toStringAsFixed(0)} Ar", Icons.trending_up)),
                ],
              ),
              const SizedBox(height: 24),

              // summary
              Row(
                children: [
                  Expanded(child: _infoTile("Marchés", "$totalMarches")),
                  const SizedBox(width: 12),
                  Expanded(child: _infoTile("Total (kg)", "${totalKg.toStringAsFixed(1)}")),
                ],
              ),
              const SizedBox(height: 16),
              _infoTile("Montant total", "${totalMontant.toStringAsFixed(0)} Ar"),

              const SizedBox(height: 20),
              const Text("Ventes récentes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              // recent sales list (future builder inside list)
              _buildRecentSalesList(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String titre, String valeur, IconData icone) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: bleu, size: 28),
          const SizedBox(height: 8),
          Text(titre, style: const TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(valeur, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: bleu)),
        ],
      ),
    );
  }

  Widget _infoTile(String titre, String valeur) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(titre, style: const TextStyle(color: Colors.black54)), Text(valeur, style: const TextStyle(fontWeight: FontWeight.bold))],
      ),
    );
  }

  Widget _buildRecentSalesList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _marcheCtrl.listerAvecDetailsPourUtilisateur(widget.idUtilisateur),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Text("Aucun marché enregistré pour le moment."));

        final rows = snapshot.data!;
        return Column(
          children: rows.map((r) {
            final id = r['id'];
            final dateDebut = r['dateDebut'] ?? '';
            final nomOperateur = r['nomOperateur'] ?? 'Inconnu';
            final totalQuantite = (r['totalQuantite'] as num?)?.toDouble() ?? 0.0;

            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text("Opérateur : $nomOperateur", style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text("Date début : $dateDebut"),
                trailing: Text("${totalQuantite.toStringAsFixed(1)} kg", style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                onTap: () {
                  // ouvrir detail marche si besoin
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
