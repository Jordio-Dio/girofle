import 'package:sqflite/sqflite.dart';
import '../../services/base_de_donnees.dart';

/// gere la remise de produit apres un achat ou sous contrat
class CollectionDAO {
  Future<int> ajouterRemise({
    required int idAchat,
    required int idCollecteur,
    required int idProduit,
    required double quantite,
  }) async {
    final db = await BaseDeDonnees.instance.base;

    return await db.insert("collections", {
      "idAchat": idAchat,
      "idCollecteur": idCollecteur,
      "idProduit": idProduit,
      "quantite": quantite,
      "date": DateTime.now().toIso8601String()
    });
  }

  Future<double> getQuantiteLivree(int idAchat) async {
    final db = await BaseDeDonnees.instance.base;
    final res = await db.rawQuery("""
      SELECT SUM(quantite) as total
      FROM collections
      WHERE idAchat = ?
    """, [idAchat]);

    return (res.first["total"] ?? 0.0) as double;
  }

  // <-- MÉTHODE AJOUTÉE : détail des remises pour un achat
  Future<List<Map<String, dynamic>>> getQuantiteLivreeDetails(int idAchat) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.rawQuery("""
      SELECT quantite, date
      FROM collections
      WHERE idAchat = ?
      ORDER BY id DESC
    """, [idAchat]);
  }

  Future<double> getQuantiteLivreeTotal(int idAchat) async {
    final db = await BaseDeDonnees.instance.base;
    final res = await db.rawQuery(
      "SELECT IFNULL(SUM(quantite), 0) as total FROM collections WHERE idAchat = ?",
      [idAchat],
    );
    if (res.isEmpty) return 0.0;
    final val = res.first['total'];
    return (val is num) ? val.toDouble() : double.parse(val.toString());
  }

}