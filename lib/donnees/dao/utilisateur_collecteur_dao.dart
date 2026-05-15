import 'package:sqflite/sqflite.dart';
import '../../services/base_de_donnees.dart';

class UtilisateurCollecteurDAO {
  final table = 'utilisateurs_collecteurs';

  /// 🔹 Associer un collecteur à un utilisateur
  Future<int> associerCollecteur(int idUtilisateur, int idCollecteur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(table, {
      'dateAssociation': DateTime.now().toIso8601String(),
      'idUtilisateur': idUtilisateur,
      'idCollecteur': idCollecteur,
    });
  }

  /// 🔹 Compter les collecteurs associés à un utilisateur donné
  Future<int> compterPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery(
      '''
      SELECT COUNT(DISTINCT idCollecteur) as total
      FROM $table
      WHERE idUtilisateur = ?
    ''',
      [idUtilisateur],
    );

    if (result.isNotEmpty){
      return (result.first['total'] as int?) ?? 0;
    }
    return  0;
  }

  /// 🔹 Lister les collecteurs associés à un utilisateur
  Future<List<Map<String, dynamic>>> obtenirCollecteursPourUtilisateur(
    int idUtilisateur,
  ) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery(
      /*'''
      SELECT c.*
      FROM collecteurs c
      INNER JOIN utilisateurs_collecteurs uc ON c.id = uc.idCollecteur
      WHERE uc.idUtilisateur = ?
    ''',*/
      '''
      SELECT (*)
      FROM collecteurs 
      WHERE utilisateurs_collecteurs.idCollecteur = collecteurs.id
      AND utilisateurs_collecteurs.idUtilisateur = ?
    ''',
      [idUtilisateur],
    );
    return result;
  }
}
