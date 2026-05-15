import 'package:diolin/controleurs/collecteur_controleur.dart';
import 'package:diolin/controleurs/utilisateur_collecteur_controleur.dart';
import 'package:diolin/services/session_service.dart';
import 'package:flutter/material.dart';
import '../../donnees/models/collecteur.dart';
import '../../donnees/dao/collecteur_dao.dart';

class PageAjoutCollecteur extends StatefulWidget {
  const PageAjoutCollecteur({super.key});

  @override
  State<PageAjoutCollecteur> createState() => _PageAjoutCollecteurState();
}

class _PageAjoutCollecteurState extends State<PageAjoutCollecteur>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _cinCtrl = TextEditingController();
  final _adresseCtrl = TextEditingController();
  final _soldeCtrl = TextEditingController();

  final _collecteurControleur = CollecteurControleur();
  final _ucControleur = UtilisateurCollecteurControleur();

  bool _chargement = false;
  String _message = "";
  final _dao = CollecteurDAO();

  late AnimationController _animationController;
  late Animation<double> _animationOpacity;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
  }

  void _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _chargement = true;
      _message = "";
    });

    //1  recuperer id utilisateur connecte
    final idUtilisateur = await SessionService.obtenirIdUtilisateur();

    _animationController.forward(from: 0);

    //2  Creer un collecteur
    final nouveauCollecteur = Collecteur(
      nom: _nomCtrl.text.trim(),
      cin: _cinCtrl.text.trim(),
      adresse: _adresseCtrl.text.trim(),
      solde: double.tryParse(_soldeCtrl.text.trim()) ?? 0,
    );

    await Future.delayed(const Duration(milliseconds: 400));

    // Soit je fais ceci
    ///  await _dao.inserer(nouveauCollecteur);

    // Enregistrer dans la table collecteurs
    final idCollecteur = await _collecteurControleur.ajouterCollecteur(
      nouveauCollecteur,
    );
    setState(() {
      _message = "Collecteur ajouté avec succès 🎉";
      _chargement = false;
    });

    // 4 Lier le collecteur a l'utilisateur connecte
    if (idUtilisateur != null && idCollecteur > 0) {
      await _ucControleur.associer(idUtilisateur, idCollecteur);
    }

    setState(() {
      _chargement = false;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Collecteur ajoute avec succes")),
    );

    await Future.delayed(const Duration(seconds: 1));
    if (mounted) Navigator.pop(context, true); // Retourner au Dashboard
  }

  @override
  Widget build(BuildContext context) {
    final bleuPrincipal = const Color(0xFF1565C0);
    final bleuClair = const Color(0xFF42A5F5);

    return Scaffold(
      body: Stack(
        children: [
          // --- Dégradé bleu vers blanc ---
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1565C0), Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 25.0,
                vertical: 40.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Bouton retour ---
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Ajouter un collecteur",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // --- Formulaire ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(60),
                        bottomLeft: Radius.circular(60),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _champTexte(
                            controleur: _nomCtrl,
                            label: "Nom du collecteur",
                            icone: Icons.person_outline,
                            validator: (v) => v == null || v.isEmpty
                                ? "Veuillez entrer le nom"
                                : null,
                          ),
                          const SizedBox(height: 18),
                          _champTexte(
                            controleur: _cinCtrl,
                            label: "Numéro CIN",
                            icone: Icons.badge_outlined,
                            validator: (v) => v == null || v.isEmpty
                                ? "Veuillez entrer le CIN"
                                : null,
                          ),
                          const SizedBox(height: 18),
                          _champTexte(
                            controleur: _adresseCtrl,
                            label: "Adresse complète",
                            icone: Icons.location_on_outlined,
                            validator: (v) => v == null || v.isEmpty
                                ? "Veuillez entrer l’adresse"
                                : null,
                          ),
                          const SizedBox(height: 18),
                         /* _champTexte(
                            controleur: _soldeCtrl,
                            label: "Solde initial (optionnel)",
                            icone: Icons.account_balance_wallet_outlined,
                            type: TextInputType.number,
                          ),*/
                          const SizedBox(height: 35),

                          _chargement
                              ? FadeTransition(
                                  opacity: _animationOpacity,
                                  child: Column(
                                    children: [
                                      CircularProgressIndicator(
                                        color: bleuPrincipal,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        "Enregistrement...",
                                        style: TextStyle(
                                          color: bleuPrincipal,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ElevatedButton(
                                  onPressed: _enregistrer,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: bleuPrincipal,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 60,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    shadowColor: bleuClair,
                                    elevation: 8,
                                  ),
                                  child: const Text(
                                    "Enregistrer",
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                          const SizedBox(height: 15),
                          if (_message.isNotEmpty)
                            Text(
                              _message,
                              style: TextStyle(
                                color: _message.contains("succès")
                                    ? bleuPrincipal
                                    : Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _champTexte({
    required TextEditingController controleur,
    required String label,
    required IconData icone,
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    final bleuPrincipal = const Color(0xFF1565C0);
    return TextFormField(
      controller: controleur,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icone, color: bleuPrincipal),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: validator,
    );
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _cinCtrl.dispose();
    _adresseCtrl.dispose();
    _soldeCtrl.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
