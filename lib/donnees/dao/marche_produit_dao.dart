import '../../services/base_de_donnees.dart';
import '../models/marche_produit.dart';

class MarcheProduitDAO {
  final _table = 'marche_produit';

  Future<int> inserer(MarcheProduit mp) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(_table, mp.enMap());
  }

  Future<double> totalQuantitePourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery(
      '''
      SELECT SUM(mp.quantite) as total 
      FROM marche_produit mp
      INNER JOIN marches m ON mp.idMarche = m.id
      WHERE m.idUtilisateur = ? 
    ''',
      [idUtilisateur],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<double> totalMontantPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery(
      '''
      SELECT SUM(mp.quantite * mp.prixUnitaire) as total 
      FROM marche_produit mp
      INNER JOIN marches m ON mp.idMarche = m.id
      WHERE m.idUtilisateur = ? 
    ''',
      [idUtilisateur],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<List<MarcheProduit>> obtenirParMarche(int idMarche) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.query(
      _table,
      where: 'idMarche = ?',
      whereArgs: [idMarche],
    );
    return r.map((e) => MarcheProduit.depuisMap(e)).toList();
  }

  Future<double> totalQuantitePourMarche(int idMarche) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.rawQuery(
      'SELECT IFNULL(SUM(quantite),0) as total FROM marche_produit WHERE idMarche = ?',
      [idMarche],
    );
    return (r.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
