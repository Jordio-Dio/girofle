import 'package:diolin/controleurs/abonnement_controleur.dart';
import 'package:diolin/donnees/dao/abonnement_dao.dart';
import 'package:flutter/material.dart';
import '../donnees/models/operateur.dart';
import 'page_ajout_operateur.dart';

class PageOperateurs extends StatefulWidget {
  final int idUtilisateur;
  const PageOperateurs({super.key, required this.idUtilisateur});

  @override
  State<PageOperateurs> createState() => _PageOperateursState();
}

class _PageOperateursState extends State<PageOperateurs> {
  final _abonnementControleur = AbonnementControleur();
  List<Operateur> _operateurs = [];

  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerOperateurs();
  }

  Future<void> _chargerOperateurs() async {
    final liste = await _abonnementControleur.operateursPourUtilisateur(widget.idUtilisateur);

    setState(() {
      _operateurs = liste;
      _chargement = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bleu = const Color(0xFF1565C0);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text("Mes opérateurs"),
        backgroundColor: bleu,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : _operateurs.isEmpty
          ? const Center(child: Text("Aucun opérateur ajouté pour le moment."))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _operateurs.length,
        itemBuilder: (context, index) {
          final o = _operateurs[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              title: Text(o.nom,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              subtitle: Text(
                  "Téléphone : ${o.telephone ?? '-'}"),
              trailing: const Icon(Icons.arrow_forward_ios_rounded,
                  size: 18, color: Colors.grey),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final ajoute = await Navigator.push(
          context,
          MaterialPageRoute(
          builder: (_) =>
          PageAjoutOperateur(idUtilisateur: widget.idUtilisateur)),
          );
          if (ajoute == true) _chargerOperateurs();
          },
        label: const Text("Ajouter"),
        icon: const Icon(Icons.add),
        backgroundColor: bleu,
      ),
    );
  }
}