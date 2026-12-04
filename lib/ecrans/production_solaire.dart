import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lieu.dart';
import '../models/lieu_actuel.dart';
import '../models/ensoleillement.dart';
import '../models/production_solaire_modele.dart';
import '../services/nasa_solaire_service.dart';
import '../calculs/calcul_solaire.dart';

class EcranProductionSolaire extends StatefulWidget {
  const EcranProductionSolaire({super.key});

  @override
  State<EcranProductionSolaire> createState() => _EcranProductionSolaireState();
}

class _EcranProductionSolaireState extends State<EcranProductionSolaire> {
  final TextEditingController _surfaceController = TextEditingController();

  final NasaSolaireService _service = NasaSolaireService();

  bool _chargement = false;
  String _erreur = '';

  double? _production;
  double? _puissance;
  double? _ensoleillementAnnuel;

  Lieu? _lieuCalcule;

  @override
  void initState() {
    super.initState();

    final modele = Provider.of<ProductionSolaireModele>(context, listen: false);

    final lieu = Provider.of<LieuActuel>(context, listen: false).lieu;

    final memeLieu =
        modele.lieu?.latitude == lieu.latitude &&
        modele.lieu?.longitude == lieu.longitude;

    // Restaurer les résultats du précédent calcul.
    if (memeLieu && modele.surface != null) {
      _surfaceController.text = modele.surface.toString();

      _production = modele.productionAnnuelle;
      _puissance = modele.puissanceCrete;
      _ensoleillementAnnuel = modele.ensoleillementAnnuel;
      _lieuCalcule = modele.lieu;
    } else {
      _surfaceController.text = '15';
    }
  }

  Future<void> _calculer(Lieu lieu) async {
    final modele = Provider.of<ProductionSolaireModele>(context, listen: false);

    modele.reinitialiser();

    final surface = double.tryParse(
      _surfaceController.text.replaceAll(',', '.'),
    );

    if (surface == null || !surface.isFinite || surface <= 0) {
      setState(() {
        _erreur = 'Veuillez saisir une surface valide.';
        _production = null;
        _puissance = null;
        _ensoleillementAnnuel = null;
      });

      return;
    }

    setState(() {
      _chargement = true;
      _erreur = '';
      _production = null;
      _puissance = null;
      _ensoleillementAnnuel = null;
      _lieuCalcule = lieu;
    });

    try {
      final Ensoleillement donnees = await _service.recupererEnsoleillement(
        lieu,
      );

      if (!mounted) return;

      // Vérifier que le lieu n'a pas changé pendant la requête.
      final lieuActuel = Provider.of<LieuActuel>(context, listen: false).lieu;

      if (lieuActuel.latitude != lieu.latitude ||
          lieuActuel.longitude != lieu.longitude) {
        setState(() {
          _chargement = false;
          _erreur = 'Le lieu a changé. Relancez le calcul.';
        });

        return;
      }

      if (donnees.moyenneAnnuelle < 0) {
        throw Exception('Données solaires indisponibles.');
      }

      if (_service.depuisCache) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Données récupérées depuis le cache'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      final production = calculerProductionAnnuelle(
        donnees.moyenneAnnuelle,
        surface,
      );

      final puissance = calculerPuissanceCrete(surface);

      final ensoleillement = calculerEnsoleillementAnnuel(
        donnees.moyenneAnnuelle,
      );

      setState(() {
        _production = production;
        _puissance = puissance;
        _ensoleillementAnnuel = ensoleillement;
        _chargement = false;
      });

      // Enregistrer les cinq informations dans Provider.
      modele.enregistrerProduction(
        lieu,
        production,
        puissance,
        surface,
        ensoleillement,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur =
            'Impossible de calculer la production. '
            'Veuillez réessayer.';
        _chargement = false;
      });
    }
  }

  @override
  void dispose() {
    _surfaceController.dispose();
    _service.fermer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lieu = Provider.of<LieuActuel>(context).lieu;

    final memeLieu =
        _lieuCalcule?.latitude == lieu.latitude &&
        _lieuCalcule?.longitude == lieu.longitude;

    return Scaffold(
      appBar: AppBar(title: const Text('Production solaire')),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              // Localisation sélectionnée.
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),

                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.green,
                        size: 30,
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text('Lieu sélectionné'),

                            Text(
                              lieu.nom,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Votre installation solaire',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _surfaceController,
                enabled: !_chargement,

                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),

                decoration: const InputDecoration(
                  labelText: 'Surface des panneaux',
                  suffixText: 'm²',
                  prefixIcon: Icon(Icons.solar_power),
                  border: OutlineInputBorder(),
                ),

                onChanged: (valeur) {
                  Provider.of<ProductionSolaireModele>(
                    context,
                    listen: false,
                  ).reinitialiser();

                  setState(() {
                    _production = null;
                    _puissance = null;
                    _ensoleillementAnnuel = null;
                    _erreur = '';
                  });
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _chargement ? null : () => _calculer(lieu),

                child: const Text('Calculer la production'),
              ),

              const SizedBox(height: 20),

              if (_chargement) const Center(child: CircularProgressIndicator()),

              if (_erreur.isNotEmpty)
                Text(_erreur, style: const TextStyle(color: Colors.red)),

              // Résultats de la production solaire.
              if (_production != null &&
                  _puissance != null &&
                  _ensoleillementAnnuel != null &&
                  memeLieu)
                Card(
                  color: Colors.green.shade50,

                  child: Padding(
                    padding: const EdgeInsets.all(20.0),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.wb_sunny,
                          color: Colors.orange,
                          size: 40,
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Production annuelle estimée',
                          style: TextStyle(fontSize: 16),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '${_production!.toStringAsFixed(2)} kWh/an',
                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),

                        const Divider(),

                        const Text('Puissance crête'),

                        Text(
                          '${_puissance!.toStringAsFixed(2)} kWc',

                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        const Text('Ensoleillement annuel'),

                        Text(
                          '${_ensoleillementAnnuel!.toStringAsFixed(2)}'
                          ' kWh/m²/an',

                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Hypothèses utilisées pour le calcul.
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Row(
                        children: [
                          Icon(Icons.info_outline),

                          SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              'Hypothèses de calcul',

                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      const Text('Rendement des panneaux : 20 %'),

                      const SizedBox(height: 8),

                      const Text('Ratio de performance : 80 %'),

                      const SizedBox(height: 8),

                      const Text('Panneaux supposés horizontaux.'),

                      const SizedBox(height: 8),

                      const Text('Année de référence : 365 jours.'),

                      const SizedBox(height: 8),

                      const Text(
                        'La production réelle peut varier selon '
                        'les conditions météorologiques et '
                        "l'installation.",
                      ),

                      const Divider(),

                      const Text(
                        'Source : NASA POWER',

                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 8),

                      const Text('Paramètre : ALLSKY_SFC_SW_DWN'),

                      const Text('Unité NASA : kWh/m²/jour'),

                      const SizedBox(height: 8),

                      const Text(
                        'Rayonnement solaire reçu sur une '
                        'surface horizontale en conditions '
                        'réelles de ciel.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
