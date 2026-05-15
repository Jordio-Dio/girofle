


/*
class BaseDeDonnees {
  BaseDeDonnees._privateConstructor();
  static final BaseDeDonnees instance = BaseDeDonnees._privateConstructor();

  static Database? _database;

  Future<Database> get base async {
    if (_database != null) return _database!;

    _database.initialis
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'stockgirofle.db'); // ← chemin exact
    print('Chemin exact de la base SQLite : $path'); // Pour debug

    _database = await openDatabase(path, version: 1, onCreate: _onCreate);

    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT,
        telephone TEXT UNIQUE NOT NULL,
        motDePasse TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS collecteurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        cin TEXT UNIQUE NOT NULL,
        adresse TEXT,
        solde REAL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS operateurs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        telephone TEXT
      )
    ''');

    // produits
    await db.execute('''
      CREATE TABLE IF NOT EXISTS produits(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prixAchat REAL,
        prixVente REAL
      )
    ''');

    // Marche
    await db.execute('''
      CREATE TABLE IF NOT EXISTS marches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idUtilisateur INTEGER,
        idOperateur INTEGER,
        dateDebut TEXT,
        dateEcheance TEXT,
        typeContrat TEXT NOT NULL DEFAULT 'comptant',
        montantAvance REAL DEFAULT 0,
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idOperateur) REFERENCES operateurs(id)
      )
    ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS marche_produit (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      idMarche INTEGER,
      idProduit INTEGER,
      prixUnitaire REAL,
      quantite REAL,
      FOREIGN KEY (idMarche) REFERENCES marches(id),
      FOREIGN KEY (idProduit) REFERENCES produits(id)
    )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS utilisateurs_collecteurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dateAssociation TEXT NOT NULL,
        idUtilisateur INTEGER,
        idCollecteur INTEGER,
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS stock (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idUtilisateur INTEGER,
        idProduit INTEGER,
        quantite REAL,
        date TEXT,
        UNIQUE(idUtilisateur, idProduit)
      )
    ''');



    // argent + produit
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mouvements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idProduit INTEGER,
        idUtilisateur INTEGER,
        idCollecteur INTEGER,
        idMarche INTEGER,
        type TEXT,
        montant REAL,
        date TEXT,
        soldeApres REAL,
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id),
        FOREIGN KEY (idMarche) REFERENCES marches(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS  abonnements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idOperateur INTEGER,
        idProduit INTEGER,
        idUtilisateur INTEGER,
        dateSouscription TEXT,
        FOREIGN KEY (idOperateur) REFERENCES operateurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id),
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id)
      );
    ''');

    // ACHATS D'UN UTILISATEUR CHEZ UN COLLECTEUR
    await db.execute('''
      CREATE TABLE IF NOT EXISTS achats(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idUtilisateur INTEGER NOT NULL,
        idCollecteur INTEGER NOT NULL,
        idProduit INTEGER NOT NULL,
        quantite REAL NOT NULL,
        prixUnitaire REAL NOT NULL,
        montantAvance REAL DEFAULT 0,
        montantTotal REAL NOT NULL,
        date TEXT NOT NULL,
        statut TEXT DEFAULT 'ouvert',
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id)
      );
    ''');

    // COLLECTIONS = PRODUITS REMIS PAR COLLECTEUR
    await db.execute('''
      CREATE TABLE IF NOT EXISTS collections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idAchat INTEGER,
        idCollecteur INTEGER,
        idProduit INTEGER,
        quantite REAL,
        prixUnitaire REAL,
        FOREIGN KEY (idAchat) REFERENCES achats(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id)
      );
    ''');

  }

  Future fermer() async {
    final db = await instance.base;
    db.close();
  }
}

 */

// 📦 lib/services/base_de_donnees.dart

import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart' show rootBundle;


/// Classe singleton pour la gestion centralisée de SQLite
class BaseDeDonnees {
  BaseDeDonnees._privateConstructor();
  static final BaseDeDonnees instance = BaseDeDonnees._privateConstructor();

  static Database? _database;
  static bool _isInitializing = false;

  /// Retourne la base SQLite (ouverte ou initialisée)
  Future<Database> get base async {
    if (_database != null) return _database!;

    // Empêche plusieurs initialisations simultanées
    while (_isInitializing) {
      await Future.delayed(const Duration(milliseconds: 50));
    }

    if (_database != null) return _database!;

    _isInitializing = true;
    _database = await _initDatabase();
    _isInitializing = false;

    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT,
        telephone TEXT UNIQUE NOT NULL,
        motDePasse TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS collecteurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        cin TEXT UNIQUE NOT NULL,
        adresse TEXT,
        solde REAL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS operateurs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        telephone TEXT
      )
    ''');

    // produits
    await db.execute('''
      CREATE TABLE IF NOT EXISTS produits(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prixAchat REAL,
        prixVente REAL
      )
    ''');

    // Marche
    await db.execute('''
      CREATE TABLE IF NOT EXISTS marches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idUtilisateur INTEGER,
        idOperateur INTEGER,
        dateDebut TEXT,
        dateEcheance TEXT,
        typeContrat TEXT NOT NULL DEFAULT 'comptant',
        montantAvance REAL DEFAULT 0,
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idOperateur) REFERENCES operateurs(id)
      )
    ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS marche_produit (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      idMarche INTEGER,
      idProduit INTEGER,
      prixUnitaire REAL,
      quantite REAL,
      FOREIGN KEY (idMarche) REFERENCES marches(id),
      FOREIGN KEY (idProduit) REFERENCES produits(id)
    )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS utilisateurs_collecteurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dateAssociation TEXT NOT NULL,
        idUtilisateur INTEGER,
        idCollecteur INTEGER,
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS stock (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idUtilisateur INTEGER,
        idProduit INTEGER,
        quantite REAL,
        date TEXT,
        UNIQUE(idUtilisateur, idProduit)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS  abonnements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idOperateur INTEGER,
        idProduit INTEGER,
        idUtilisateur INTEGER,
        dateSouscription TEXT,
        FOREIGN KEY (idOperateur) REFERENCES operateurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id),
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id)
      )
    ''');

    // argent + produit
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mouvements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idProduit INTEGER,
        idUtilisateur INTEGER,
        idCollecteur INTEGER,
        idMarche INTEGER,
        type TEXT,
        montant REAL,
        date TEXT,
        soldeApres REAL,
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id),
        FOREIGN KEY (idMarche) REFERENCES marches(id)
      )
    ''');

    // ACHATS D'UN UTILISATEUR CHEZ UN COLLECTEUR
    await db.execute('''
      CREATE TABLE IF NOT EXISTS achats(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idUtilisateur INTEGER NOT NULL,
        idCollecteur INTEGER NOT NULL,
        idProduit INTEGER NOT NULL,
        quantite REAL NOT NULL,
        prixUnitaire REAL NOT NULL,
        montantAvance REAL DEFAULT 0,
        montantTotal REAL NOT NULL,
        date TEXT NOT NULL,
        statut TEXT DEFAULT 'ouvert',
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id)
      )
    ''');

    // COLLECTIONS = PRODUITS REMIS PAR COLLECTEUR
    await db.execute('''
      CREATE TABLE IF NOT EXISTS collections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        idAchat INTEGER,
        idCollecteur INTEGER,
        idProduit INTEGER,
        quantite REAL,
        prixUnitaire REAL,
        FOREIGN KEY (idAchat) REFERENCES achats(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id),
        FOREIGN KEY (idProduit) REFERENCES produits(id)
      )
    ''');
  }

  /// Initialise la base locale (copie depuis assets si besoin)
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'stockgirofle.db');

    print('🚀 Initialisation de la base SQLite...');
    print('📁 Emplacement: $path');

    // Si la base existe, ouverture directe
    if (await databaseExists(path)) {
      print('✅ Base existante détectée, ouverture directe...');
      return await openDatabase(path, version: 1);
    }

    // Sinon, création automatique + _onCreate()
    print('📦 Aucune base trouvée, création automatique via _onCreate()...');

    try {
      // Copie la base depuis les assets si elle existe
      final data = await rootBundle.load('assets/stockgirofle.db');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(path).writeAsBytes(bytes, flush: true);
      print('📦 Base copiée depuis assets.');
    } catch (e) {
      print('⚠️ Aucune base dans assets — création automatique.');
      return await openDatabase(path, version: 1, onCreate: _onCreate);
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate, // ici tu crées toutes tes tables
    );
  }

  /// Copie la base pré-remplie depuis assets/
  Future<void> _copierBaseDepuisAssets(String path) async {
    final data = await rootBundle.load('assets/stockgirofle.db');
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    final dir = Directory(dirname(path));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    await File(path).writeAsBytes(bytes, flush: true);
  }

  /// Crée une base minimaliste en cas d’échec
  Future<void> _creerBaseMinimaliste(String path) async {
    print('🆘 Création d’une base de secours...');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS marches(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            created_at TEXT
          )
        ''');
        await db.insert('marches', {
          'nom': 'Marché Principal',
          'created_at': DateTime.now().toIso8601String(),
        });
      },
    );
    await db.close();
  }

  /// Vérifie toutes les tables existantes (debug)
  Future<void> verifierBase() async {
    final db = await base;
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'",
    );
    print('📋 Tables: ${tables.map((t) => t['name']).toList()}');
  }

  /// Ferme proprement la base
  Future<void> fermer() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      print('🛑 Base SQLite fermée');
    }
  }

  /// 🔄 Permet de forcer la recopie des assets (utile pour debug)
  static Future<void> forcerRecopie() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'stockgirofle.db');

    if (await databaseExists(path)) {
      await deleteDatabase(path);
      print('🧹 Ancienne base supprimée');
    }

    _database = null;
    _isInitializing = false;
    await instance.base;
  }
}
