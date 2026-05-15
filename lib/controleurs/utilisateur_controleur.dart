import '../donnees/models/utilisateur.dart';
import '../donnees/dao/utilisateur_dao.dart';

class UtilisateurControleur {
  final _dao = UtilisateurDAO();

  /// 🔹 Inscrire un nouvel utilisateur
  Future<bool> inscrire(Utilisateur utilisateur) async {
    try {
      // Vérifie si un utilisateur avec ce téléphone existe déjà
      final existe =
      await _dao.obtenirParTelephoneEtMotDePasse(utilisateur.telephone, utilisateur.motDePasse);

      // Si on veut seulement vérifier par téléphone, on peut ajouter une autre méthode dans le DAO
      // Ici, on suppose que tu n'as pas encore cette méthode, donc on essaie l'insertion directement.

      await _dao.inserer(utilisateur);
      return true;
    } catch (e) {
      // Si le téléphone existe déjà (erreur SQLite unique constraint)
      return false;
    }
  }

  /// 🔹 Connexion d’un utilisateur existant
  Future<Utilisateur?> connecter(String telephone, String motDePasse) async {
    return await _dao.obtenirParTelephoneEtMotDePasse(telephone, motDePasse);
  }
}
