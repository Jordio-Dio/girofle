import '../donnees/dao/achat_dao.dart';
import '../donnees/dao/mouvement_dao.dart';
import '../donnees/dao/stock_dao.dart';
import '../donnees/models/achat.dart';

class AchatControleur {
  final _achatDao = AchatDAO();
  final _mvtDao = MouvementDAO();
  final _stockDao = StockDAO();

/*
  Future<int> enregistrerAchat(Achat achat) async {

    // 1. Insérer l'achat
    final idAchat = await _achatDao.inserer(achat.enMap());

    // 2. Mouvement ACHAT
    await _mvtDao.enregistrer({
      "idUtilisateur": achat.idUtilisateur,
      "idCollecteur": achat.idCollecteur,
      "idProduit": achat.idProduit,
      "type": "achat",
      "montant": achat.montantTotal,
      "date": achat.date,
    });

    // 3. Mouvement AVANCE au collecteur
    if (achat.montantAvance > 0) {
      await _mvtDao.enregistrer({
        "idUtilisateur": achat.idUtilisateur,
        "idCollecteur": achat.idCollecteur,
        "type": "avanceCollecteur",
        "montant": achat.montantAvance,
        "date": achat.date,
      });
    }

    // 4. Mise à jour STOCK
    await _stockDao.ajouter(
      achat.idUtilisateur,
      achat.idProduit,
      achat.quantite,
    );

    return idAchat;
  }*/

  Future<List<Map<String, dynamic>>> listeAchats(int idUtilisateur) {
    return _achatDao.getAchatsUtilisateur(idUtilisateur);
  }
}