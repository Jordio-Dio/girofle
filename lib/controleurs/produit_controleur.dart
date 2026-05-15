import '../donnees/dao/produit_dao.dart';
import '../donnees/models/produit.dart';

class ProduitControleur {
  final _dao = ProduitDAO();

  Future<int> inserer(Produit produit) async => await _dao.inserer(produit);

  Future<Produit?> obtenirParNom(String nom) async =>
      await _dao.obtenirParNom(nom);

  Future<List<Produit>> listerTous() async => await _dao.tous();
}