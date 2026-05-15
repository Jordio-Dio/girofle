import '../donnees/dao/marche_dao.dart';
import '../donnees/dao/marche_produit_dao.dart';
import '../donnees/models/marche.dart';
import '../donnees/models/marche_produit.dart';

class MarcheControleur {
  final _dao = MarcheDAO();
  final _mpDao = MarcheProduitDAO();

  Future<int> inserer(Marche marche) async => await _dao.inserer(marche);

  Future<int> creerMarcheAvecProduits(
    Marche marche,
    List<MarcheProduit> produits,
  ) async {
    final idMarche = await _dao.inserer(marche); // insert marche
    // si dao.inserer renvoie un id SQLite (int) selon ta DAO
    // ici on suppose que la méthode renvoie l'id (ou adapter)
    // insérer les produits liés
    for (final p in produits) {
      p.idMarche = idMarche;
      await _mpDao.inserer(p);
    }
    return idMarche;
  }

  Future<double> totalPrixMarchesUtilisateur(int idUtilisateur) async {
    return await _dao.totalPrixMarchesUtilisateur(idUtilisateur);
  }

  Future<List<Marche>> listerPourUtilisateur(int idUtilisateur) async =>
      await _dao.listerPourUtilisateur(idUtilisateur);

  Future<int> compterPourUtilisateur(int idUtilisateur) async {
    return await _dao.compterPourUtilisateur(idUtilisateur);
  }

  /// nouvelle methode : liste des marches avec details (nom operateur, quantite)
  Future<List<Map<String, dynamic>>> listerAvecDetailsPourUtilisateur(
    int idUtilisateur,
  ) async {
    return await _dao.listerAvecDetailsPourUtilisateur(idUtilisateur);
  }

  /// Creer marché complet
  Future<void> creerMarcheComplet({
    required Marche marche,
    required MarcheProduit marcheProduit,
  }) async {
    await _dao.insererMarcheComplet(marche, marcheProduit);
  }
}
