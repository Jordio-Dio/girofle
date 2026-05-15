// lib/vues/page_dashboard.dart
import 'package:diolin/controleurs/collecteur_controleur.dart';
import 'package:diolin/controleurs/utilisateur_collecteur_controleur.dart';
import 'package:diolin/services/session_service.dart';
import 'package:diolin/vues/page_ajout_achat.dart';
import 'package:diolin/vues/page_ajout_collecteur.dart';
import 'package:diolin/vues/page_ajout_marche.dart';
import 'package:diolin/vues/page_ajout_solde.dart';
import 'package:diolin/vues/page_connexion.dart';
import 'package:diolin/vues/page_dashboard_achat.dart';
import 'package:diolin/vues/page_dashboard_marche.dart';
import 'package:flutter/material.dart';

import '../controleurs/mouvement_controleur.dart';
import '../donnees/dao/stock_dao.dart';

class PageDashboard extends StatefulWidget {
  final int idUtilisateur; // identifiant d'utilisateur connecté

  const PageDashboard({super.key, required this.idUtilisateur});

  @override
  State<PageDashboard> createState() => _PageDashboardState();
}

class _PageDashboardState extends State<PageDashboard> {
  final _stockDao = StockDAO();
  List<Map<String, dynamic>> _stocks = [];

  final Color bleuFonce = const Color(0xFF1565C0);
  final Color bleuClair = const Color(0xFF42A5F5);
  final Color fondClair = const Color(0xFFF8F9FB);

  bool _chargement = true;
  final _ucControleur = UtilisateurCollecteurControleur();
  final _collecteurControlleur = CollecteurControleur();
  int _nbCollecteurs = 0;
  String _nomUtilisateur = "";

  double _solde = 0;

  final _mvmCtrl = MouvementControleur();
  final _ucCtrl = UtilisateurCollecteurControleur();

  int _pageIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // initialise les pages synchrones avec idUtilisateur fourni
    _pages = [
      const SizedBox(), // note : builder pour accès scaffold
      PageDashboardMarche(idUtilisateur: widget.idUtilisateur),
      PageDashboardAchat(idUtilisateur: widget.idUtilisateur),
    ];
    _initialiserDashboard();
  }

  Future<void> _initialiserDashboard() async {
    await _chargerDonnees(widget.idUtilisateur);
  }

  Future<void> _chargerDonnees(int idUtilisateur) async {
    try {
      final nom = await SessionService.obtenirNomUtilisateur();
      double soldeActuel = await _mvmCtrl.getSolde(idUtilisateur);
      int nbUC = await _ucCtrl.compterPourUtilisateur(idUtilisateur);
      final stocks = await _stockDao.getStockParUtilisateur(idUtilisateur);

      if (!mounted) return;
      setState(() {
        _nomUtilisateur = nom ?? "Utilisateur";
        _solde = soldeActuel;
        _nbCollecteurs = nbUC;
        _stocks = stocks;
        _chargement = false;
      });

      setState(() {});
    } catch (e) {
      debugPrint("Erreur chargement dashboard: $e");
      if (mounted) setState(() => _chargement = false);
    }
  }

  /// Ouvre le formulaire et recharge apres ajout
  Future<void> _ouvrirPageAjoutCollecteur() async {
    final ajoute = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PageAjoutCollecteur()),
    );

    if (ajoute == true) {
      await _chargerDonnees(widget.idUtilisateur);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nouveau collecteur ajouté avec succès"),
          backgroundColor: Colors.blue,
        ),
      );
    }
  }

  /// ICI LE  build  principale
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondClair,
      drawer: _buildDrawer(),
      floatingActionButton: _buildFAB(),
      bottomNavigationBar: _buildBottomNav(),
      body: _pageIndex == 0 ? _buildDashboard() : _pages[_pageIndex],
    );
  }

  Widget _buildFAB() {
    if (_pageIndex == 0) {
      return FloatingActionButton(
        backgroundColor: bleuFonce,
        onPressed: _ouvrirPageAjoutCollecteur,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      );
    } else if (_pageIndex == 1) {
      return FloatingActionButton(
        backgroundColor: bleuFonce,
        onPressed: () async {
          final ajoute = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PageAjoutMarche(idUtilisateur: widget.idUtilisateur),
            ),
          );
          if (ajoute == true) await _chargerDonnees(widget.idUtilisateur);
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_shopping_cart, color: Colors.white),
      );
    } else {
      return FloatingActionButton(
        backgroundColor: bleuFonce,
        onPressed: () async {
          final ajoute = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PageAjoutAchat(idUtilisateur: widget.idUtilisateur),
            ),
          );
          if (ajoute == true) await _chargerDonnees(widget.idUtilisateur);
        },
        child: const Icon(Icons.add_sharp, color: Colors.white),
      );
    }
  }

  Widget _buildDashboard() {
    // Utilisation de ListView pour éviter les conflits de layout
    return RefreshIndicator(
      onRefresh: () async {
        _chargerDonnees(widget.idUtilisateur);
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Builder(
                builder: (context) {
                  return IconButton(
                    icon: const Icon(
                      Icons.menu,
                      color: Colors.black87,
                      size: 30,
                    ),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  );
                },
              ),
              const CircleAvatar(
                radius: 24,
                backgroundImage: AssetImage(
                  'assets/images/profile_placeholder.png',
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            "Bonjour, $_nomUtilisateur 👋",
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const Text(
            "Bon retour parmi nous !",
            style: TextStyle(color: Colors.black54, fontSize: 15),
          ),
          const SizedBox(height: 25),

          // cartes statistiques
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _carteStatistique(
                titre: "Collecteurs",
                valeur: _nbCollecteurs.toString(),
                icone: Icons.group,
              ),
              _carteStatistique(
                titre: "Solde Actuel",
                valeur: "${formatMontant(_solde)} Ar",
                icone: Icons.account_balance_wallet,
              ),
            ],
          ),

          const SizedBox(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Produits en stock",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {},
                child: Text("Voir tout", style: TextStyle(color: bleuFonce)),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // contenu stock
          if (_chargement)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_stocks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  "Aucun produit en stock.",
                  style: TextStyle(color: Colors.black54, fontSize: 16),
                ),
              ),
            )
          else
            ..._stocks.map((item) {
              final nom = item["nomProduit"] ?? '--';
              final double qte = (item["quantite"] as num?)?.toDouble() ?? 0.0;
              final date = item["date"];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: bleuClair.withOpacity(0.15),
                    child: Icon(
                      Icons.shopping_basket,
                      color: bleuFonce,
                      size: 26,
                    ),
                  ),
                  title: Text(
                    nom,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    "fiovana farany : ${date ?? '--'}",
                    style: const TextStyle(color: Colors.black54),
                  ),
                  trailing: Text(
                    "${formatMontant(qte)} kg",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: bleuFonce,
                    ),
                  ),
                ),
              );
            }).toList(),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // Drawer
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            /*
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [bleuFonce, bleuClair],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(
                      'assets/images/profile_placeholder.png',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${_nomUtilisateur}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const Text(
                        "Utilisateur",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            */
            // ================ HEADER ================//
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(
                      'assets/images/profile_placeholder.png',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nomUtilisateur,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            _itemDrawer(
              Icons.dashboard,
              "Accueil",
              onTap: () => Navigator.pop(context),
            ),
            _itemDrawer(
              Icons.account_balance,
              "Ajouter argent au solde",
              onTap: () async {
                final ajoute = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PageAjoutSolde(idUtilisateur: widget.idUtilisateur),
                  ),
                );
                if (ajoute == true) await _chargerDonnees(widget.idUtilisateur);
              },
            ),
            _itemDrawer(
              Icons.grain,
              "Ajouter un produit",
              onTap: () async {

              },
            ),
            const Spacer(),
            const Divider(),
            _itemDrawer(
              Icons.logout,
              "Déconnexion",
              rouge: true,
              onTap: () async {
                await SessionService.deconnecter();
                if (mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const PageConnexion()),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Les items contenus dans drawer
  Widget _itemDrawer(
    IconData icone,
    String titre, {
    bool rouge = false,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          shape: BoxShape.circle,
        ),
        child: Icon(icone, color: Colors.blue.shade700, size: 20),
      ),
      title: Text(
        titre,
        style: TextStyle(
          color: rouge ? Colors.redAccent : Colors.black87,
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
      ),
      onTap: onTap,
      trailing: const Icon(Icons.chevron_right),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _pageIndex,
      onTap: (index) async {
        if (index != _pageIndex) {
          setState(() => _pageIndex = index);
        }
        await _chargerDonnees(widget.idUtilisateur);
      },
      backgroundColor: Colors.white,
      selectedItemColor: bleuFonce,
      unselectedItemColor: Colors.black45,
      showUnselectedLabels: true,
      elevation: 10,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: "Accueil",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag),
          label: "Marchés",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.store_rounded),
          label: "Achats",
        ),
      ],
    );
  }

  Widget _carteStatistique({
    required String titre,
    required String valeur,
    required IconData icone,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.43,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: bleuFonce, size: 30),
          const SizedBox(height: 12),
          Text(
            valeur,
            style: TextStyle(
              color: bleuFonce,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            titre,
            style: const TextStyle(color: Colors.black54, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // Utilitaire simple pour afficher un montant (adapte si tu as ta propre fonction)
  /*
  String formatMontant(num montant) {
    if (montant == 0) return "0";
    return montant.toString();
  }*/
}
