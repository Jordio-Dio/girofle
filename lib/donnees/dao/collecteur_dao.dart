import 'package:diolin/donnees/models/collecteur.dart';
import 'package:diolin/services/base_de_donnees.dart';
import 'package:sqflite/sqflite.dart';
import '../../services/database_helper.dart';
import '../models/utilisateur_collecteur.dart';

class CollecteurDAO {
  final _table = 'collecteurs';

  Future<int> inserer(Collecteur c) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(_table, c.enMap());
  }

  Future<List<Collecteur>> tous() async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.query(_table);
    return result.map((e) => Collecteur.depuisMap(e)).toList();
  }

  Future<int> supprimer(int id) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> mettreAJour(Collecteur c) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.update(
      _table,
      c.enMap(),
      where: 'id = ?',
      whereArgs: [c.id],
    );
  }

  // Nombres total de collecteurs
  Future<int> compter() async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery('SELECT COUNT(*) AS total FROM $_table');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> mettreAJourSolde(int idCollecteur, double nouveauSolde) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.update(
      _table,
      {'solde': nouveauSolde},
      where: 'id = ?',
      whereArgs: [idCollecteur],
    );
  }

  /// Récupère les collecteurs associés à un utilisateur (table utilisateurs_collecteurs)
  Future<List<Map<String, dynamic>>> getCollecteursUtilisateur(
    int idUtilisateur,
  ) async {
    final db = await BaseDeDonnees.instance.base;

    return await db.rawQuery(
      """
      SELECT c.*
      FROM collecteurs c
      INNER JOIN utilisateurs_collecteurs uc ON uc.idCollecteur = c.id
      WHERE uc.idUtilisateur = ?
    """,
      [idUtilisateur],
    );
  }
}
