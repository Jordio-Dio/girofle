import '../../services/base_de_donnees.dart';
import '../models/operateur.dart';

class OperateurDAO {
  final _table = 'operateurs';
  Future<int> inserer(Operateur o) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(_table, o.enMap());
  }

  Future<List<Operateur>> tous() async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.query(_table);
    return r.map((e) => Operateur.depuisMap(e)).toList();
  }

  Future<int> compterPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery(
      '''
      SELECT COUNT(DISTINCT idOperateur) as total
      FROM abonnements
      WHERE idUtilisateur = ?
    ''',
      [idUtilisateur],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getOperateurs() async {
    final db = await BaseDeDonnees.instance.base;
    return await db.query("operateurs");
  }
}
