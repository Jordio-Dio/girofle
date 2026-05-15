import 'package:sqflite/sqflite.dart';

import '../../services/base_de_donnees.dart';
import '../models/produit.dart';

class ProduitDAO {
  final _table = 'produits';
  Future<int> inserer(Produit p) async {
    final db = await BaseDeDonnees.instance.base;
    return await db.insert(_table, p.enMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Produit>> tous() async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.query(_table, orderBy: 'nom ASC');
    return r.map((e) => Produit.depuisMap(e)).toList();
  }

  Future<Produit?> obtenirParId(int id) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.query(_table, where: 'id = ?', whereArgs: [id]);
    return r.isNotEmpty ? Produit.depuisMap(r.first) : null;
  }

  Future<Produit?> obtenirParNom(String nom) async {
    final db = await BaseDeDonnees.instance.base;
    final r = await db.query(_table, where: 'nom = ?', whereArgs: [nom]);
    if (r.isNotEmpty) {
      return Produit.depuisMap(r.first);
    }
    return  null;
  }


  /// Récupère tous les produits
  Future<List<Map<String, dynamic>>> getAllProduits() async {
    final db = await BaseDeDonnees.instance.base;
    return await db.query("produits", orderBy: "nom ASC");
  }

  /// Alias optionnel si tu avais déjà "getProduits()"
  Future<List<Map<String, dynamic>>> getProduits() async {
    return await getAllProduits();
  }


}
