import '../donnees/dao/operateur_dao.dart';
import '../donnees/models/operateur.dart';

class OperateurControleur {
  final _dao = OperateurDAO();

  Future<int> inserer(Operateur o) async => await _dao.inserer(o);

  Future<List<Operateur>> listerTous() async => await _dao.tous();

  Future<int> compterPourUtilisateur(int idUtilisateur) async =>
      await _dao.compterPourUtilisateur(idUtilisateur);
}