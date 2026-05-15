import 'package:sqflite/sqflite.dart';

import '../donnees/dao/mouvement_dao.dart';
import '../services/base_de_donnees.dart';
import '../donnees/models/mouvement.dart';

class MouvementControleur {
  final _dao = MouvementDAO();

  /// 🔹 Enregistrer un mouvement normal
  Future<int> enregistrerMouvement(Mouvement m) async {
    return await _dao.inserer(m);
  }

  /// 🔹 Statistiques d’achat
  Future<Map<String, double>> obtenirStatistiquesAchat(
    int idUtilisateur,
  ) async {
    return await _dao.obtenirStatistiquesAchat(idUtilisateur);
  }

  /// 🔹 Enregistrer un mouvement + mise à jour automatique du stock / solde
  Future<void> enregistrerMouvementEtMettreAJourStock(
    Mouvement m,
    int idUtilisateur,
    int idProduit,
    double quantite,
  ) async {
    final db = await BaseDeDonnees.instance.base;

    await db.transaction((txn) async {
      // 1️⃣ Insérer le mouvement
      await txn.insert('mouvements', m.enMap());

      // 2️⃣ Mettre à jour le stock utilisateur selon le type de mouvement
      switch (m.type) {
        case "achat":
          // on ajoute au stock
          await txn.rawUpdate(
            '''
            UPDATE stock
            SET quantite = IFNULL(quantite, 0) + ?
            WHERE idUtilisateur = ? AND idProduit = ?
          ''',
            [quantite, idUtilisateur, idProduit],
          );

          // si aucune ligne n’a été affectée (nouveau produit)
          final count = Sqflite.firstIntValue(
            await txn.rawQuery(
              '''
            SELECT COUNT(*) FROM stock WHERE idUtilisateur = ? AND idProduit = ?
          ''',
              [idUtilisateur, idProduit],
            ),
          );
          if (count == 0) {
            await txn.insert('stock', {
              'idUtilisateur': idUtilisateur,
              'idProduit': idProduit,
              'quantite': quantite,
              'date': DateTime.now().toIso8601String(),
            });
          }
          break;

        case "vente":
          // on retire du stock
          await txn.rawUpdate(
            '''
            UPDATE stock
            SET quantite = IFNULL(quantite, 0) - ?
            WHERE idUtilisateur = ? AND idProduit = ?
          ''',
            [quantite, idUtilisateur, idProduit],
          );
          break;

        case "avance":
          // avance donnée à un collecteur → solde collecteur augmente
          await txn.rawUpdate(
            '''
            UPDATE collecteurs
            SET solde = IFNULL(solde, 0) + ?
            WHERE id = ?
          ''',
            [m.montant, m.idCollecteur],
          );
          break;

        case "remboursement":
          // remboursement → solde collecteur diminue
          await txn.rawUpdate(
            '''
            UPDATE collecteurs
            SET solde = IFNULL(solde, 0) - ?
            WHERE id = ?
          ''',
            [m.montant, m.idCollecteur],
          );
          break;
      }
    });
  }

  // ------------------------------------------------------
  // SOLDE
  // ------------------------------------------------------

  Future<double> getSolde(int idUtilisateur) async {
    return await _dao.getSoldeActuel(idUtilisateur);
  }

  // ------------------------------------------------------
  // CRUD MOUVEMENT SIMPLE
  // ------------------------------------------------------

  Future<int> ajouterMouvement(Mouvement m) async {
    return await _dao.inserer(m);
  }

  Future<List<Mouvement>> lister(int idUtilisateur) async {
    return await _dao.listerParUtilisateur(idUtilisateur);
  }

  // ------------------------------------------------------
  // STATISTIQUES POUR DASHBOARD
  // ------------------------------------------------------

  Future<double> totalAvances(int idUtilisateur) async {
    return await _dao.totalAvancesPourUtilisateur(idUtilisateur);
  }

  Future<double> totalAchats(int idUtilisateur) async {
    return await _dao.totalAchatsPourUtilisateur(idUtilisateur);
  }

  Future<Map<String, double>> statsAchat(int idUtilisateur) async {
    return await _dao.obtenirStatistiquesAchat(idUtilisateur);
  }

  // ------------------------------------------------------
  // AJOUT DE SOLDE (dépôt manuel)
  // ------------------------------------------------------
  Future<bool> ajouterSolde({
    required int idUtilisateur,
    required double montant,
  }) async {
    try {
      final db = await BaseDeDonnees.instance.base;

      await db.transaction((txn) async {
        await _dao.enregistrerAvecTxn(
          txn,
          idUtilisateur: idUtilisateur,
          type: 'recette',
          montant: montant,
        );
      });

      return true;
    } catch (e) {
      print("❌ ERREUR ajouterSolde : $e");
      return false;
    }
  }

  // ------------------------------------------------------
  // AVANCE → avance donnée par opérateur ou par utilisateur
  // ------------------------------------------------------
  Future<bool> enregistrerAvance({
    required int idUtilisateur,
    int? idCollecteur,
    int? idMarche,
    int? idProduit,
    required double montant,
    required bool avanceOperateur, // false = avanceCollecteur
  }) async {
    try {
      final type = avanceOperateur ? "avance" : "avanceCollecteur";

      final db = await BaseDeDonnees.instance.base;

      await db.transaction((txn) async {
        await _dao.enregistrerAvecTxn(
          txn,
          idUtilisateur: idUtilisateur,
          idCollecteur: idCollecteur,
          idProduit: idProduit,
          idMarche: idMarche,
          type: type,
          montant: montant,
        );
      });

      return true;
    } catch (e) {
      print("❌ ERREUR enregistrerAvance : $e");
      return false;
    }
  }

  // ------------------------------------------------------
  // ACHAT DE PRODUIT
  // ------------------------------------------------------
  Future<bool> enregistrerAchat({
    required int idUtilisateur,
    required int idCollecteur,
    required int idProduit,
    required double quantiteKg,
    required double prixUnitaire,
  }) async {
    try {
      final double montant = quantiteKg * prixUnitaire;

      final db = await BaseDeDonnees.instance.base;

      await db.transaction((txn) async {
        await _dao.enregistrerAvecTxn(
          txn,
          idUtilisateur: idUtilisateur,
          idCollecteur: idCollecteur,
          idProduit: idProduit,
          type: "achat",
          montant: montant,
        );
      });

      return true;
    } catch (e) {
      print("❌ ERREUR enregistrerAchat : $e");
      return false;
    }
  }

  // ------------------------------------------------------
  // MARCHÉ → débuts, avances, collecte
  // ------------------------------------------------------
  Future<bool> enregistrerMarche({
    required int idUtilisateur,
    required int idOperateur,
    required int idProduit,
    required DateTime dateDebut,
    DateTime? dateEcheance,
    required double prixUnitaire,
    required double? montantAvance, // peut être null
  }) async {
    try {
      final db = await BaseDeDonnees.instance.base;

      await db.transaction((txn) async {
        // 1. Ajout du mouvement du marché (avance ou non)
        if (montantAvance != null && montantAvance > 0) {
          await _dao.enregistrerAvecTxn(
            txn,
            idUtilisateur: idUtilisateur,
            idMarche: null, // march→ produit traité ailleurs
            idProduit: idProduit,
            type: "avance_marche",
            montant: montantAvance,
          );
        }
      });

      return true;
    } catch (e) {
      print("❌ ERREUR enregistrerMarche : $e");
      return false;
    }
  }

  // ------------------------------------------------------
  // REMBOURSEMENT
  // ------------------------------------------------------
  Future<bool> enregistrerRemboursement({
    required int idUtilisateur,
    required double montant,
    int? idCollecteur,
    int? idMarche,
  }) async {
    try {
      final db = await BaseDeDonnees.instance.base;

      await db.transaction((txn) async {
        await _dao.enregistrerAvecTxn(
          txn,
          idUtilisateur: idUtilisateur,
          idCollecteur: idCollecteur,
          idMarche: idMarche,
          type: "remboursement",
          montant: montant,
        );
      });

      return true;
    } catch (e) {
      print("❌ ERREUR enregistrerRemboursement : $e");
      return false;
    }
  }

  // ------------------------------------------------------
  // HISTORIQUE COMPLET + FILTRES
  // ------------------------------------------------------
  Future<List<Map<String, dynamic>>> filtrer({
    required int idUtilisateur,
    String? type,
    DateTime? debut,
    DateTime? fin,
    String? search,
  }) async {
    return await _dao.getMouvementsParUtilisateur(
      idUtilisateur,
      type: type,
      dateFrom: debut,
      dateTo: fin,
      search: search,
    );
  }
}
