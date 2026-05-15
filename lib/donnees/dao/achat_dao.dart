import 'package:diolin/donnees/dao/stock_dao.dart';
import 'package:diolin/donnees/models/achat.dart';
import 'package:sqflite/sqflite.dart';
import '../../services/base_de_donnees.dart';
import 'mouvement_dao.dart';

class AchatDAO {
  final _table = "achats";
  final MouvementDAO _mouvementDao = MouvementDAO();
  final _stockDao = StockDAO();

  // ------------------------------------------------------
  // 🔥 Enregistrement COMPLET d'un achat AVEC transaction
  // ------------------------------------------------------
  Future<int> enregistrerAchatComplet({required Achat achat}) async {
    int idUtilisateur = achat.idUtilisateur;
    int idCollecteur = achat.idCollecteur;
    int idProduit = achat.idProduit;
    double quantite = achat.quantite;
    double prixUnitaire = achat.prixUnitaire;
    double total = achat.montantTotal;

    final soldeActuel = await _mouvementDao.getSoldeActuel(idUtilisateur);
    if (total > soldeActuel) {
      throw Exception("SOLDE_INSUFFISANT");
    }

    final db = await BaseDeDonnees.instance.base;

    return await db.transaction((txn) async {
      // 1️⃣ Insertion achat
      final idAchat = await txn.insert(_table, {
        "idUtilisateur": idUtilisateur,
        "idCollecteur": idCollecteur,
        "idProduit": idProduit,
        "quantite": quantite,
        "prixUnitaire": prixUnitaire,
        "montantTotal": total,
        "date": DateTime.now().toIso8601String(),
      });

      // 2️⃣ Mouvement financier (ACHAT = argent sort)
      await _mouvementDao.enregistrerAvecTxn(
        txn,
        idUtilisateur: idUtilisateur,
        idCollecteur: idCollecteur,
        idProduit: idProduit,
        type: "achat",
        montant: total,
      );

      // ✅ Met à jour le stock (entrée)
      await _stockDao.mettreAJourStock(
        txn,
        idUtilisateur: idUtilisateur,
        idProduit: idProduit,
        quantite: quantite,
        entree: true, /// Car c'est un achat => entree de stock
      );

      return idAchat;
    });
  }

  // ------------------------------------------------------
  // 🔄 Récupérer tous les achats d’un utilisateur
  // ------------------------------------------------------
  Future<List<Map<String, dynamic>>> getAchatsUtilisateur(
    int idUtilisateur,
  ) async {
    final db = await BaseDeDonnees.instance.base;

    return await db.rawQuery(
      """
      SELECT a.*, 
             c.nom AS nomCollecteur, 
             p.nom AS nomProduit
      FROM achats a
      JOIN collecteurs c ON c.id = a.idCollecteur
      JOIN produits p ON p.id = a.idProduit
      WHERE a.idUtilisateur = ?
      ORDER BY a.id DESC
    """,
      [idUtilisateur],
    );
  }

  // ------------------------------------------------------
  // 🔍 Récupérer 1 achat
  // ------------------------------------------------------
  Future<Map<String, dynamic>?> getAchatById(int id) async {
    final db = await BaseDeDonnees.instance.base;
    final res = await db.query(_table, where: "id = ?", whereArgs: [id]);
    return res.isNotEmpty ? res.first : null;
  }

  // ------------------------------------------------------
  // ✏ Modifier un achat
  // (⚠️ NE MODIFIE PAS les mouvements existants pour éviter erreurs)
  // ------------------------------------------------------
  Future<int> mettreAJour(int id, Map<String, dynamic> data) async {
    final db = await BaseDeDonnees.instance.base;

    return await db.update(_table, data, where: "id = ?", whereArgs: [id]);
  }
}
