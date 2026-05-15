import '../donnees/dao/marche_produit_dao.dart';
import '../donnees/models/marche_produit.dart';

class MarcheProduitControleur {
  final _dao = MarcheProduitDAO();

  Future<int> inserer(MarcheProduit mp) async => await _dao.inserer(mp);

  Future<double> totalQuantitePourUtilisateur(int idUtilisateur) async =>
      await _dao.totalQuantitePourUtilisateur(idUtilisateur);

  Future<double> totalMontantPourUtilisateur(int idUtilisateur) async =>
      await _dao.totalMontantPourUtilisateur(idUtilisateur);
}