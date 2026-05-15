import '../donnees/dao/utilisateur_collecteur_dao.dart';

class UtilisateurCollecteurControleur {
  final _dao = UtilisateurCollecteurDAO();

  Future<int> compterPourUtilisateur(int idUtilisateur) async {
    return await _dao.compterPourUtilisateur(idUtilisateur);
  }

  Future<List<Map<String, dynamic>>> obtenirCollecteursPourUtilisateur(
    int idUtilisateur,
  ) async {
    return await _dao.obtenirCollecteursPourUtilisateur(idUtilisateur);
  }

  Future<int> associer(int idUtilisateur, int idCollecteur) async {
    return await _dao.associerCollecteur(idUtilisateur, idCollecteur);
  }
}
