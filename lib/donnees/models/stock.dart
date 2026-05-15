class Stock {
  int? id;
  int? idUtilisateur;
  int? idProduit;
  double quantite;
  String? date;

  Stock({
    this.id,
    this.idUtilisateur,
    this.idProduit,
    required this.quantite,
    this.date,
  });

  Map<String, dynamic> enMap() => {
    'id': id,
    'idUtilisateur': idUtilisateur,
    'idProduit': idProduit,
    'quantite': quantite,
    'date': date,
  };

  static Stock depuisMap(Map<String, dynamic> m) => Stock(
    id: m['id'],
    idUtilisateur: m['idUtilisateur'],
    idProduit: m['idProduit'],
    quantite: (m['quantite'] as num).toDouble(),
    date: m['date'],
  );
  
}
