import 'package:sqflite/sqflite.dart';
import '../../services/base_de_donnees.dart';

class AbonnementDAO {
  final table = 'abonnements';

  Future<int> inserer(int idUtilisateur, int idOperateur, {int? idProduit}) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(table, {
      'idUtilisateur': idUtilisateur,
      'idOperateur': idOperateur,
      'idProduit': idProduit,
      'dateSouscription': DateTime.now().toIso8601String(),
    });
  }

  /// 🔹 Vérifie si un opérateur est déjà lié à cet utilisateur
  Future<bool> estDejaAbonne(int idUtilisateur, int idOperateur) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery('''
      SELECT id FROM abonnements
      WHERE idUtilisateur = ? AND idOperateur = ?
    ''', [idUtilisateur, idOperateur]);
    return result.isNotEmpty;
  }

  /// 🔹 Retourne tous les opérateurs liés à un utilisateur
  Future<List<Map<String, dynamic>>> operateursPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery('''
      SELECT o.*
      FROM operateurs o
      INNER JOIN abonnements a ON a.idOperateur = o.id
      WHERE a.idUtilisateur = ?
    ''', [idUtilisateur]);
    return result;
  }

  /// 🔹 Supprime un abonnement
  Future<int> supprimer(int idUtilisateur, int idOperateur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.delete(
      table,
      where: 'idUtilisateur = ? AND idOperateur = ?',
      whereArgs: [idUtilisateur, idOperateur],
    );
  }

  Future<List<Map<String, dynamic>>> listerPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.rawQuery('''
      SELECT a.id, a.idOperateur, a.idProduit, o.nom AS operateur, p.nom AS produit
      FROM abonnements a
      JOIN operateurs o ON o.id = a.idOperateur
      JOIN produits p ON p.id = a.idProduit
      WHERE a.idUtilisateur = ?
      ORDER BY a.id DESC
    ''', [idUtilisateur]);
  }

  Future<bool> existeDeja(int idUtilisateur, int idOperateur, int idProduit) async {
    final db = await BaseDeDonnees.instance.base;
    final res = await db.rawQuery('''
      SELECT id FROM abonnements WHERE idUtilisateur = ? AND idOperateur = ? AND idProduit = ?
    ''', [idUtilisateur, idOperateur, idProduit]);
    return res.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getAbonnementsUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.rawQuery("""
      SELECT a.*, o.nom AS operateurNom, p.nom AS produitNom
      FROM abonnements a
      JOIN operateurs o ON o.id = a.idOperateur
      JOIN produits p ON p.id = a.idProduit
      WHERE a.idUtilisateur = ?
    """, [idUtilisateur]);
  }

  Future<List<Map<String, dynamic>>> getOperateursUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.rawQuery("""
      SELECT DISTINCT o.id, o.nom
      FROM abonnements a
      JOIN operateurs o ON o.id = a.idOperateur
      WHERE a.idUtilisateur = ?
    """, [idUtilisateur]);
  }

  Future<List<Map<String, dynamic>>> getProduitsDeOperateur(int idUtilisateur, int idOperateur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.rawQuery("""
      SELECT p.id, p.nom
      FROM abonnements a
      JOIN produits p ON p.id = a.idProduit
      WHERE a.idUtilisateur = ? AND a.idOperateur = ?
    """, [idUtilisateur, idOperateur]);
  }

  Future<int> compterOperateursPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery(
      '''
      SELECT COUNT(DISTINCT idOperateur) as total
      FROM $table
      WHERE idUtilisateur = ?
    ''',
      [idUtilisateur],
    );

    if (result.isNotEmpty){
      return (result.first['total'] as int?) ?? 0;
    } else {
      print("\n\n Utilisateurs nao rw zero");
    }
    return  0;
  }

}