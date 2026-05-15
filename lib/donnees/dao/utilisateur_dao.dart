import 'package:sqflite/sqflite.dart';
import '../models/utilisateur.dart';
import '../../services/base_de_donnees.dart';

class UtilisateurDAO {

  final table = 'utilisateurs';

  Future<int> inserer(Utilisateur utilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(table, utilisateur.enMap());
  }

  Future<Utilisateur?> obtenirParTelephoneEtMotDePasse(String telephone, String motDePasse) async {

    try {
      final db = await BaseDeDonnees.instance.base;
      final resultat = await db.query(
        table,
        where: 'telephone = ? AND motDePasse = ?',
        whereArgs: [telephone, motDePasse],
      );

      if (resultat.isNotEmpty) {
        return Utilisateur.depuisMap(resultat.first);
      }
      return null;

    } catch(e) {
      print("Erreur DAO connexion : $e");
      return null;
    }

  }
}

