
import 'package:sqflite/sqflite.dart';

import '../../services/base_de_donnees.dart';
import '../models/mouvement.dart';

class MouvementDAO {
  final _table = 'mouvements';

  // ------------------------------------------------------
  // INSERTION SIMPLE (hors transaction)
  // ------------------------------------------------------
  Future<int> inserer(Mouvement m) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(_table, m.enMap());
  }

  Future<void> enregistrer(Map<String, dynamic> data) async {
    final db = await BaseDeDonnees.instance.base;
    await db.insert(_table, data);
  }

  // ------------------------------------------------------
  // STATS ACHAT
  // ------------------------------------------------------
  Future<Map<String, double>> obtenirStatistiquesAchat(
    int idUtilisateur,
  ) async {
    final db = await BaseDeDonnees.instance.base;

    final result = await db.rawQuery(
      '''
      SELECT IFNULL(SUM(montant),0) AS total, 
             COUNT(id) AS nombre 
      FROM mouvements
      WHERE type = 'achat' AND idUtilisateur = ?
      ''',
      [idUtilisateur],
    );

    if (result.isNotEmpty) {
      return {
        'total': (result.first['total'] as num).toDouble(),
        'nombre': (result.first['nombre'] as num).toDouble(),
      };
    }

    return {'total': 0, 'nombre': 0};
  }

  // ------------------------------------------------------
  // LISTE SIMPLE
  // ------------------------------------------------------
  Future<List<Mouvement>> listerParUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;

    final rows = await db.query(
      _table,
      where: 'idUtilisateur = ?',
      whereArgs: [idUtilisateur],
      orderBy: 'date DESC',
    );

    return rows.map((e) => Mouvement.depuisMap(e)).toList();
  }

  // ------------------------------------------------------
  // TOTAUX
  // ------------------------------------------------------
  Future<double> totalAvancesPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;

    final r = await db.rawQuery(
      '''
      SELECT IFNULL(SUM(montant), 0) AS total 
      FROM $_table 
      WHERE idUtilisateur = ? AND type = 'avance'
      ''',
      [idUtilisateur],
    );

    return (r.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> totalAchatsPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;

    final res = await db.rawQuery(
      '''
      SELECT IFNULL(SUM(montant),0) as total
      FROM $_table
      WHERE idUtilisateur = ? AND type = 'achat'
      ''',
      [idUtilisateur],
    );

    return (res.first['total'] as num?)?.toDouble() ?? 0;
  }

  // ------------------------------------------------------
  // SOLDE ACTUEL (basé sur le dernier mouvement)
  // ------------------------------------------------------
  Future<double> getSoldeActuel(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;

    final res = await db.rawQuery(
      '''
      SELECT soldeApres 
      FROM $_table 
      WHERE idUtilisateur = ?
      ORDER BY id DESC 
      LIMIT 1
      ''',
      [idUtilisateur],
    );

    if (res.isEmpty) return 0;

    final solde = res.first["soldeApres"];
    if (solde is int) return solde.toDouble();
    if (solde is double) return solde;
    return double.tryParse(solde.toString()) ?? 0;
  }

  // ------------------------------------------------------
  // COMPORTEMENT PAR TYPE
  // ------------------------------------------------------
  bool _isCredit(String type) {
    return [
      'vente',
      'avance_marche',
      'recette',
      'remboursement',
      'solde_add',
      'avance',
    ].contains(type);
  }

  bool _isDebit(String type) {
    return [
      'achat',
      'avanceCollecteur',
      'transport',
      'frais',
      'sortie',
    ].contains(type);
  }

  // ------------------------------------------------------
  // (Transaction) LIT LE SOLDE AVANT
  // ------------------------------------------------------
  Future<double> _dernierSoldeAvecTxn(
    Transaction txn,
    int idUtilisateur,
  ) async {
    final res = await txn.rawQuery(
      '''
      SELECT soldeApres 
      FROM $_table 
      WHERE idUtilisateur = ?
      ORDER BY id DESC 
      LIMIT 1
      ''',
      [idUtilisateur],
    );

    if (res.isEmpty) return 0.0;

    final s = res.first['soldeApres'];
    if (s is int) return s.toDouble();
    if (s is double) return s;
    return double.tryParse(s.toString()) ?? 0.0;
  }

  // ------------------------------------------------------
  // INSERTION DANS UNE TRANSACTION
  // ------------------------------------------------------
  Future<void> enregistrerAvecTxn(
    Transaction txn, {
    required int idUtilisateur,
    int? idCollecteur,
    int? idProduit,
    int? idMarche,
    required String type,
    required double montant,
  }) async {
    // SOLDE AVANT
    final double soldeAvant = await _dernierSoldeAvecTxn(txn, idUtilisateur);

    // CALCUL
    double soldeApres = soldeAvant;

    if (_isCredit(type)) {
      soldeApres += montant;
    } else if (_isDebit(type)) {
      soldeApres -= montant;
    }

    if (type == "achat" && montant > soldeAvant) {
      throw Exception("SOLDE_INSUFFISANT");
    }

    // INSERTION
    await txn.insert(_table, {
      'idUtilisateur': idUtilisateur,
      'idCollecteur': idCollecteur,
      'idProduit': idProduit,
      'idMarche': idMarche,
      'type': type,
      'montant': montant,
      'soldeApres': soldeApres,
      'date': DateTime.now().toIso8601String(),
    });


  }

  // ------------------------------------------------------
  // CHARGER LES MOUVEMENTS AVEC FILTRES (pour historique)
  // ------------------------------------------------------
  Future<List<Map<String, dynamic>>> getMouvementsParUtilisateur(
    int idUtilisateur, {
    String? type,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
  }) async {
    final db = await BaseDeDonnees.instance.base;

    final where = StringBuffer('idUtilisateur = ?');
    final args = <dynamic>[idUtilisateur];

    if (type != null && type.isNotEmpty) {
      where.write(' AND type = ?');
      args.add(type);
    }

    if (dateFrom != null) {
      where.write(' AND date >= ?');
      args.add(dateFrom.toIso8601String());
    }

    if (dateTo != null) {
      where.write(' AND date <= ?');
      args.add(dateTo.toIso8601String());
    }

    if (search != null && search.trim().isNotEmpty) {
      final s = '%${search.trim()}%';
      where.write(
        ' AND (type LIKE ? OR date LIKE ? OR CAST(montant AS TEXT) LIKE ?)',
      );
      args.addAll([s, s, s]);
    }

    return await db.query(
      _table,
      where: where.toString(),
      whereArgs: args,
      orderBy: 'date DESC',
    );
  }

  Future<bool> verifierSoldeSuffisant(int idUtilisateur, double montant) async {
    final solde = await getSoldeActuel(idUtilisateur);
    return solde >= montant;
  }

}
