import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    // Initialisation de la base si elle n'existe pas encore
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Chemin correct pour Flutter : stockage interne de l'application
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'stockgirofle.db');

    // Ouvre ou crée la base
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Création des tables
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT,
        telephone TEXT UNIQUE NOT NULL,
        mot_de_passe TEXT NOT NULL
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
      CREATE TABLE IF NOT EXISTS utilisateurs_collecteurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dateAssociation TEXT NOT NULL,
        idUtilisateur INTEGER,
        idCollecteur INTEGER,
        FOREIGN KEY (idUtilisateur) REFERENCES utilisateurs(id),
        FOREIGN KEY (idCollecteur) REFERENCES collecteurs(id)
      )
    ''');
  }

  // Optionnel : fonction pour réinitialiser la table (utile en dev)
  Future<void> resetUtilisateurTable() async {
    final db = await database;
    await db.delete('utilisateurs');
  }
}