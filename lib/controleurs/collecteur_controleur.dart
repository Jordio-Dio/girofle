import '../donnees/dao/collecteur_dao.dart';
import '../donnees/models/collecteur.dart';

class CollecteurControleur {
  final _dao = CollecteurDAO();

  Future<int> ajouterCollecteur(Collecteur collecteur) async {
    return await _dao.inserer(collecteur);
  }

  Future<int> compterCollecteurs() async {
    return await _dao.compter();
  }

  Future<List<Collecteur>> lister() async {
    return await _dao.tous();
  }
}