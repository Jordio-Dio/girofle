import 'package:diolin/donnees/dao/mouvement_dao.dart';
import 'package:diolin/donnees/dao/stock_dao.dart';

import '../../services/base_de_donnees.dart';
import '../models/marche.dart';
import '../models/marche_produit.dart';
import '../models/mouvement.dart';

class MarcheDAO {
  final _mouvementDAO = MouvementDAO();
  final _table = 'marches';
  final stockDAO = StockDAO();

  Future<int> inserer(Marche m) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(_table, m.enMap());
  }

  Future<List<Marche>> listerPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.query(
      _table,
      where: 'idUtilisateur = ?',
      whereArgs: [idUtilisateur],
      orderBy: 'dateDebut DESC',
    );
    return r.map((e) => Marche.depuisMap(e)).toList();
  }

  Future<int> dernierId() async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.rawQuery(
      'SELECT id FROM $_table ORDER BY id DESC LIMIT 1',
    );
    if (r.isNotEmpty) return r.first['id'] as int;
    return 0;
  }

  Future<int> compterPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.rawQuery(
      'SELECT COUNT(*) as total FROM $_table WHERE idUtilisateur = ?',
      [idUtilisateur],
    );
    return (r.first['total'] as int?) ?? 0;
  }

  Future<double> totalPrixMarchesUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.rawQuery(
      'SELECT SUM(prixUnitaire) as total FROM $_table WHERE idUtilisateur = ?',
      [idUtilisateur],
    );
    return (r.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// -----------------------
  /// Méthode utile : lister les marchés
  /// avec nom opérateur et quantité totale par marché.
  /// Retour : List<Map> contenant { 'id', 'dateDebut', 'nomOperateur', 'totalQuantite' }
  Future<List<Map<String, dynamic>>> listerAvecDetailsPourUtilisateur(
    int idUtilisateur,
  ) async {
    final db = await BaseDeDonnees.instance.base;
    final result = await db.rawQuery(
      '''
      SELECT
        m.id,
        m.dateDebut,
        COALESCE(o.nom, 'Inconnu') as nomOperateur,
        IFNULL(SUM(mp.quantite), 0) as totalQuantite
      FROM marches m
      LEFT JOIN operateurs o ON m.idOperateur = o.id
      LEFT JOIN marche_produit mp ON mp.idMarche = m.id
      WHERE m.idUtilisateur = ?
      GROUP BY m.id, m.dateDebut, o.nom
      ORDER BY m.dateDebut DESC
    ''',
      [idUtilisateur],
    );

    return result.map((r) {
      // s'assurer des types
      return {
        'id': r['id'],
        'dateDebut': r['dateDebut'],
        'nomOperateur': r['nomOperateur'],
        'totalQuantite': (r['totalQuantite'] as num?)?.toDouble() ?? 0.0,
      };
    }).toList();
  }

  // --------------------------------------------------------------------
  // INSÉRER UN MARCHÉ COMPLET AVEC mouvement AVANCE (transaction)
  // --------------------------------------------------------------------
  Future<int> insererMarcheComplet(
    Marche marche,
    MarcheProduit marcheProduit,
  ) async {
    final db = await BaseDeDonnees.instance.base;

    return await db.transaction((txn) async {
      // 1) insérer MARCHÉ
      final idMarche = await txn.insert("marches", {
        "idUtilisateur": marche.idUtilisateur,
        "idOperateur": marche.idOperateur,
        "dateDebut": marche.dateDebut,
        "dateEcheance": marche.dateEcheance,
        "typeContrat": marche.typeContrat,
        "montantAvance": marche.montantAvance,
      });

      // 2) insérer le PRODUIT DU MARCHÉ
      await txn.insert("marche_produit", {
        "idMarche": idMarche,
        "idProduit": marcheProduit.idProduit,
        "quantite": marcheProduit.quantite,
        "prixUnitaire": marcheProduit.prixUnitaire,
      });

      // 3) si avance → mouvement
      if (marche.montantAvance > 0) {
        await _mouvementDAO.enregistrerAvecTxn(
          txn,
          idUtilisateur: marche.idUtilisateur,
          idProduit: marcheProduit.idProduit,
          idMarche: idMarche,
          type: "avance",
          montant: marche.montantAvance,
        );
      } else if (marche.montantAvance == 0) {
        await _mouvementDAO.enregistrerAvecTxn(
          txn,
          idUtilisateur: marche.idUtilisateur,
          idProduit: marcheProduit.idProduit,
          idMarche: idMarche,
          type: "vente",
          montant: (marcheProduit.quantite ?? 0) * (marcheProduit.prixUnitaire ?? 0)
        );
      }



      // 4️⃣5️ Mettre à jour le stock (sortie du produit vendu)
      await stockDAO.mettreAJourStock(
        txn,/// Passe la transaction ici,
        idUtilisateur: marche.idUtilisateur,
        idProduit: marcheProduit.idProduit!,
        quantite: marcheProduit.quantite!,
        entree: false,
      );

      return idMarche;
    });
  }

  // --------------------------------------------------------------------
  // LISTE DES MARCHÉS POUR UN UTILISATEUR
  // --------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> getMarches(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;

    return await db.rawQuery(
      """
      SELECT marches.*, operateurs.nom AS nomOperateur 
      FROM marches 
      JOIN operateurs ON operateurs.id = marches.idOperateur
      WHERE marches.idUtilisateur = ?
      ORDER BY marches.id DESC
    """,
      [idUtilisateur],
    );
  }

  // --------------------------------------------------------------------
  // RÉCUPÉRER PRODUITS D’UN MARCHÉ
  // --------------------------------------------------------------------
  Future<Map<String, dynamic>?> getMarcheProduit(int idMarche) async {
    final db = await BaseDeDonnees.instance.base;

    final res = await db.rawQuery(
      """
      SELECT mp.*, produits.nom AS nomProduit
      FROM marche_produit mp
      JOIN produits ON produits.id = mp.idProduit
      WHERE idMarche = ?
    """,
      [idMarche],
    );

    return res.isEmpty ? null : res.first;
  }

  /// Liste simplifiée de marchés + détails (opérateur, produit, quantite, date)
  Future<List<Map<String, dynamic>>> listerMarches(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.rawQuery(
      '''
      SELECT m.id, o.nom as operateur, p.nom as produit, mp.quantite, m.dateDebut, m.typeContrat, m.montantAvance
      FROM marches m
      JOIN operateurs o ON o.id = m.idOperateur
      JOIN marche_produit mp ON mp.idMarche = m.id
      JOIN produits p ON p.id = mp.idProduit
      WHERE m.idUtilisateur = ?
      ORDER BY m.dateDebut DESC
    ''',
      [idUtilisateur],
    );
  }
}
