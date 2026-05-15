import 'package:flutter/material.dart';
import '../../controleurs/utilisateur_controleur.dart';
import '../../donnees/models/utilisateur.dart';
import 'page_connexion.dart';

class PageInscription extends StatefulWidget {
  const PageInscription({super.key});

  @override
  State<PageInscription> createState() => _PageInscriptionState();
}

class _PageInscriptionState extends State<PageInscription>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  final _motDePasseCtrl = TextEditingController();

  final _controleur = UtilisateurControleur();

  bool _chargement = false;
  String _message = "";

  late AnimationController _animationController;
  late Animation<double> _animationOpacity;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationOpacity =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
  }

  void _inscrire() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _chargement = true;
      _message = "";
    });

    _animationController.forward(from: 0);

    // Combine nom et prénom seulement si le prénom est renseigné
    final nomComplet = _prenomCtrl.text.trim().isEmpty
        ? _nomCtrl.text.trim()
        : "${_prenomCtrl.text.trim()} ${_nomCtrl.text.trim()}";

    final utilisateur = Utilisateur(
      nom: nomComplet,
      telephone: _telephoneCtrl.text.trim(),
      motDePasse: _motDePasseCtrl.text.trim(),
    );

    final ok = await _controleur.inscrire(utilisateur);
    await Future.delayed(const Duration(milliseconds: 900));

    if (ok) {
      setState(() => _message = "Inscription réussie 🎉");
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PageConnexion()),
        );
      }
    } else {
      setState(() {
        _message = "Ce numéro de téléphone est déjà utilisé.";
        _chargement = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bleuPrincipal = const Color(0xFF1565C0);
    final bleuClair = const Color(0xFF42A5F5);

    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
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

            // --- Contenu principal ---
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  const Icon(Icons.person_add,
                      color: Colors.white, size: 90),
                  const SizedBox(height: 15),
                  const Text(
                    "Créer un compte",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 70),

                  // --- Conteneur blanc arrondi ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 40),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(80),
                        bottomLeft: Radius.circular(80),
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
                          Row(
                            children: [
                              // --- Prénom (facultatif) ---
                              Expanded(
                                child: TextFormField(
                                  controller: _prenomCtrl,
                                  decoration: InputDecoration(
                                    labelText: "Prénom (facultatif)",
                                    prefixIcon: Icon(Icons.person_outline,
                                        color: bleuPrincipal),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // --- Nom (obligatoire) ---
                              Expanded(
                                child: TextFormField(
                                  controller: _nomCtrl,
                                  decoration: InputDecoration(
                                    labelText: "Nom",
                                    prefixIcon: Icon(Icons.person,
                                        color: bleuPrincipal),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  validator: (v) => v == null || v.isEmpty
                                      ? "Entrez votre nom"
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _telephoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: "Téléphone",
                              prefixIcon:
                              Icon(Icons.phone, color: bleuPrincipal),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? "Veuillez entrer votre numéro"
                                : null,
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _motDePasseCtrl,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: "Mot de passe",
                              prefixIcon:
                              Icon(Icons.lock, color: bleuPrincipal),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? "Veuillez entrer un mot de passe"
                                : null,
                          ),
                          const SizedBox(height: 35),

                          // --- Bouton ou Loader ---
                          _chargement
                              ? FadeTransition(
                            opacity: _animationOpacity,
                            child: Column(
                              children: [
                                CircularProgressIndicator(
                                    color: bleuPrincipal),
                                const SizedBox(height: 12),
                                Text(
                                  "Création du compte...",
                                  style: TextStyle(
                                      color: bleuPrincipal,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          )
                              : ElevatedButton(
                            onPressed: _inscrire,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: bleuPrincipal,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 50, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              shadowColor: bleuClair,
                              elevation: 8,
                            ),
                            child: const Text(
                              "S’inscrire",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const PageConnexion()),
                              );
                            },
                            child: Text(
                              "Déjà un compte ? Se connecter",
                              style: TextStyle(
                                color: bleuPrincipal,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (_message.isNotEmpty)
                            Text(
                              _message,
                              style: TextStyle(
                                color: _message.contains("réussie")
                                    ? bleuPrincipal
                                    : Colors.red[700],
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
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _telephoneCtrl.dispose();
    _motDePasseCtrl.dispose();
    _animationController.dispose();
    super.dispose();
  }
}