import 'package:sqflite/sqflite.dart';

import '../../services/base_de_donnees.dart';
import '../models/stock.dart';

class StockDAO {
  final _table = 'stock';
  Future<int> inserer(Stock s) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(_table, s.enMap());
  }

  Future<List<Stock>> obtenirParUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.query(
      _table,
      where: 'idUtilisateur = ?',
      whereArgs: [idUtilisateur],
    );
    return r.map((e) => Stock.depuisMap(e)).toList();
  }

  Future<int> incrementerStock(
    int idUtilisateur,
    int idProduit,
    double quantite,
    String date,
  ) async {
    final db = await BaseDeDonnees.instance.base;
    // essayer de trouver une ligne resulte
    final r = await db.query(
      _table,
      where: 'idUtilisateur = ? AND idProduit = ?',
      whereArgs: [idUtilisateur, idProduit],
    );
    if (r.isNotEmpty) {
      final existing = Stock.depuisMap(r.first);
      final newQt = existing.quantite + quantite;
      return await db.update(
        _table,
        {'quantite': newQt, 'date': date},
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    } else {
      final id = await db.insert(_table, {
        'idUtilisateur': idUtilisateur,
        'idProduit': idProduit,
        'quantite': quantite,
        'date': date,
      });
      return id;
    }
  }

  ///   NOUVELLES METHODES

  Future<void> insererOuMettreAJour({
    required int idUtilisateur,
    required int idProduit,
    required double quantite,
  }) async {
    final db = await BaseDeDonnees.instance.base;

    // Vérifie si ce produit existe déjà dans le stock
    final res = await db.query(
      _table,
      where: 'idUtilisateur = ? AND idProduit = ?',
      whereArgs: [idUtilisateur, idProduit],
    );

    if (res.isNotEmpty) {
      final ancienneQuantite =
          (res.first['quantite'] as num?)?.toDouble() ?? 0.0;
      final nouvelleQuantite = ancienneQuantite + quantite;
      await db.update(
        _table,
        {'quantite': nouvelleQuantite},
        where: 'idUtilisateur = ? AND idProduit = ?',
        whereArgs: [idUtilisateur, idProduit],
      );
    } else {
      await db.insert(_table, {
        'idUtilisateur': idUtilisateur,
        'idProduit': idProduit,
        'quantite': quantite,
        'date': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<double> totalStockPourUtilisateur(int idUtilisateur) async {
    final db = await BaseDeDonnees.instance.base;
    final res = await db.rawQuery(
      '''
      SELECT IFNULL(SUM(quantite),0) as total
      FROM $_table
      WHERE idUtilisateur = ?
    ''',
      [idUtilisateur],
    );
    return (res.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<void> ajouter(
    int idUtilisateur,
    int idProduit,
    double quantite,
  ) async {
    final db = await BaseDeDonnees.instance.base;

    final existe = await db.query(
      "stock",
      where: "idUtilisateur = ? AND idProduit = ?",
      whereArgs: [idUtilisateur, idProduit],
    );

    if (existe.isEmpty) {
      await db.insert("stock", {
        "idUtilisateur": idUtilisateur,
        "idProduit": idProduit,
        "quantite": quantite,
        "date": DateTime.now().toIso8601String(),
      });
    } else {
      final ancienneQuantite = existe.first["quantite"] as double;
      await db.update(
        "stock",
        {
          "quantite": ancienneQuantite + quantite,
          "date": DateTime.now().toIso8601String(),
        },
        where: "idUtilisateur = ? AND idProduit = ?",
        whereArgs: [idUtilisateur, idProduit],
      );
    }
  }

  Future<List<Map<String, dynamic>>> getStockParUtilisateur(
    int idUtilisateur,
  ) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.rawQuery(
      '''
      SELECT s.idProduit, p.nom AS nomProduit, s.quantite, s.date
      FROM stock s
      JOIN produits p ON p.id = s.idProduit
      WHERE s.idUtilisateur = ?
    ''',
      [idUtilisateur],
    );
  }

  Future<void> mettreAJourStock(Transaction txn,{
    required int idUtilisateur,
    required int idProduit,
    required double quantite,
    required bool entree, // true = achat, false = vente
     // <-- transaction facultative
  }) async {

    // Vérifie s'il existe déjà une ligne pour ce produit
    final res = await txn.rawQuery(
      'SELECT quantite FROM stock WHERE idUtilisateur=? AND idProduit=?',
      [idUtilisateur, idProduit],
    );

    double qteActuelle = res.isNotEmpty
        ? (res.first['quantite'] as num).toDouble()
        : 0.0;

    final nouvelleQuantite = entree
        ? qteActuelle + quantite
        : (qteActuelle - quantite).clamp(0, double.infinity);

    if (res.isEmpty) {
      await txn.insert('stock', {
        'idUtilisateur': idUtilisateur,
        'idProduit': idProduit,
        'quantite': nouvelleQuantite,
        'date': DateTime.now().toIso8601String(),
      });
    } else {
      await txn.update(
        'stock',
        {
          'quantite': nouvelleQuantite,
          'date': DateTime.now().toIso8601String(),
        },
        where: 'idUtilisateur=? AND idProduit=?',
        whereArgs: [idUtilisateur, idProduit],
      );
    }
  }
}
