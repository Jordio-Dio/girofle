import 'dart:async';

import '../donnees/dao/abonnement_dao.dart';
import '../donnees/models/operateur.dart';

class AbonnementControleur {
  final _dao = AbonnementDAO();

  Future<int> abonner(int idUtilisateur, int idOperateur, {int? idProduit}) async {
    final deja = await _dao.estDejaAbonne(idUtilisateur, idOperateur);
    if (!deja) {
      return await _dao.inserer(idUtilisateur, idOperateur, idProduit: idProduit);
    }
    return 0; // déjà lié
  }

  Future<List<Operateur>> operateursPourUtilisateur(int idUtilisateur) async {
    final resultats =  await _dao.operateursPourUtilisateur(idUtilisateur);
    return resultats.map((map) => Operateur.depuisMap(map)).toList();
  }

  Future<int> supprimer(int idUtilisateur, int idOperateur) async {
    return await _dao.supprimer(idUtilisateur, idOperateur);
  }

  Future<int> compterOperateursPourUtilisateur(int idUtilisateur) async {
    return await _dao.compterOperateursPourUtilisateur(idUtilisateur);
  }
}