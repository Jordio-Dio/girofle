/*
import 'package:diolin/services/base_de_donnees.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'vues/page_connexion.dart';
import 'vues/page_dashboard.dart';
import 'services/session_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final d = await BaseDeDonnees.instance.base;
  final p = await d.query("produits");
  print("Produits = $p");


  final db = await BaseDeDonnees.instance.base;
  print("📦 Base SQLite initialisée !");
  await BaseDeDonnees.instance.verifierBase();

  final prefs = await SharedPreferences.getInstance();

  final idUtilisateur = prefs.getInt('idUtilisateur');

  runApp(StockGirofleApp(idUtilisateur: idUtilisateur));
}

class StockGirofleApp extends StatelessWidget {
  final int? idUtilisateur;
  const StockGirofleApp({super.key, this.idUtilisateur});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockGirofle',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _verifierSession();
  }

  void _verifierSession() async {

    await Future.delayed(const Duration(seconds: 2));

    final idUtilisateur = await SessionService.obtenirIdUtilisateur();


    if (!mounted) return;

    if (idUtilisateur != null) {
      /*
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PageDashboard(idUtilisateur: idUtilisateur),
        ),
      );*/
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PageDashboard(idUtilisateur: idUtilisateur))
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PageConnexion()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[700],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.local_florist, size: 100, color: Colors.white),
            SizedBox(height: 20),
            Text(
              "StockProduit",
              style: TextStyle(color: Colors.white, fontSize: 28),
            ),
          ],
        ),
      ),
    );
  }
}
*/
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

// 🧩 Importation de tes services et pages
import 'services/base_de_donnees.dart';
import 'services/session_service.dart';
import 'vues/page_connexion.dart';
import 'vues/page_dashboard.dart';

void main() async {
  // ✅ Assure l’initialisation avant d’utiliser Flutter
  WidgetsFlutterBinding.ensureInitialized();

  print('🚀 Démarrage de StockGirofle...');

  // ✅ Initialisation sécurisée de la base SQLite
  try {
    Database db = await BaseDeDonnees.instance.base;
    print("✅ Base SQLite initialisée avec succès.");

    // Vérifie les tables existantes (utile pour debug et release)
    final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'");
    print("📋 Tables trouvées : ${tables.map((t) => t['name']).toList()}");

    // Vérifie la présence de la table produits
    final produitsExist = await db.rawQuery(
        "SELECT COUNT(*) as total FROM sqlite_master WHERE name='produits'");
    if ((produitsExist.first['total'] as int) == 1) {
      print("✅ Table 'produits' détectée.");
    } else {
      print("⚠️ Table 'produits' absente dans la base.");
    }
  } catch (e) {
    print("❌ Erreur lors de l'initialisation de la base : $e");
  }

  // ✅ Vérifie si un utilisateur est connecté
  final prefs = await SharedPreferences.getInstance();
  final idUtilisateur = prefs.getInt('idUtilisateur');
  final estConnecte = await SessionService.estConnecte();

  // ✅ Lance l’application principale
  runApp(StockGirofleApp(
    idUtilisateur: idUtilisateur,
    estConnecte: estConnecte,
  ));
}

/// Classe principale de ton application
class StockGirofleApp extends StatelessWidget {
  final int? idUtilisateur;
  final bool estConnecte;

  const StockGirofleApp({
    super.key,
    this.idUtilisateur,
    required this.estConnecte,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockGirofle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          color: Color(0xFF1565C0), // Bleu professionnel
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
      ),
      home: SplashScreen(
        estConnecte: estConnecte,
        idUtilisateur: idUtilisateur,
      ),
    );
  }
}

/// Écran d’attente avec redirection automatique
class SplashScreen extends StatefulWidget {
  final bool estConnecte;
  final int? idUtilisateur;

  const SplashScreen({
    super.key,
    required this.estConnecte,
    required this.idUtilisateur,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _naviguerApresChargement();
  }

  Future<void> _naviguerApresChargement() async {
    await Future.delayed(const Duration(seconds: 2)); // petit effet splash

    if (!mounted) return;

    if (widget.estConnecte && widget.idUtilisateur != null) {
      print("👤 Utilisateur connecté : ${widget.idUtilisateur}");
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PageDashboard(idUtilisateur: widget.idUtilisateur!),
        ),
      );
    } else {
      print("🔐 Aucune session trouvée — redirection vers la connexion");
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PageConnexion()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1565C0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_florist, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              "StockGirofle",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),
            const SizedBox(height: 10),
            Text(
              "Initialisation...",
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}