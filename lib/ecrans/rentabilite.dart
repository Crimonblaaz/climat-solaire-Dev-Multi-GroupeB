import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lieu.dart';
import '../models/lieu_actuel.dart';
import '../models/production_solaire_modele.dart';
import '../models/tarif_electricite.dart';
import '../services/cre_service.dart';
import '../calculs/calcul_rentabilite.dart';
import '../calculs/constantes_rentabilite.dart';

class EcranRentabilite extends StatefulWidget {
  const EcranRentabilite({super.key});

  @override
  State<EcranRentabilite> createState() => _EcranRentabiliteState();
}

class _EcranRentabiliteState extends State<EcranRentabilite> {
  final CreService _service = CreService();

  final TextEditingController _coutController = TextEditingController();

  final TextEditingController _tauxController = TextEditingController(
    text: (tauxAutoconsommationParDefaut * 100).toString(),
  );

  bool _chargement = false;
  String _erreur = '';

  TarifElectricite? _tarif;

  double? _energieAutoconsommee;
  double? _energieRevendue;
  double? _economies;
  double? _revenus;
  double? _gainAnnuel;
  double? _tempsRetour;

  Lieu? _lieuCalcule;
  double? _productionCalculee;
  double? _surfaceCalculee;

  @override
  void initState() {
    super.initState();

    final modele = Provider.of<ProductionSolaireModele>(context, listen: false);

    final puissance = modele.puissanceCrete;

    if (puissance != null) {
      _coutController.text = calculerCoutInstallation(puissance)
          .toStringAsFixed(2);
    }
  }

  void _effacerResultats() {
    _energieAutoconsommee = null;
    _energieRevendue = null;
    _economies = null;
    _revenus = null;
    _gainAnnuel = null;
    _tempsRetour = null;
    _erreur = '';
  }

  Future<void> _calculer() async {
    final modele = Provider.of<ProductionSolaireModele>(context, listen: false);

    final lieu = Provider.of<LieuActuel>(context, listen: false).lieu;

    final production = modele.productionAnnuelle;
    final surface = modele.surface;

    final cout = double.tryParse(_coutController.text.replaceAll(',', '.'));

    final taux = double.tryParse(_tauxController.text.replaceAll(',', '.'));

    setState(() {
      _effacerResultats();
      _tarif = null;
    });

    // Validation du cout.
    if (cout == null || !cout.isFinite || cout <= 0) {
      setState(() {
        _erreur = 'Veuillez saisir un coût valide.';
      });
      return;
    }

    // Validation du taux d'autoconsommation.
    if (taux == null || !taux.isFinite || taux < 0 || taux > 100) {
      setState(() {
        _erreur =
            'Le taux d’autoconsommation doit être compris '
            'entre 0 et 100 %.';
      });
      return;
    }

    if (production == null ||
        !production.isFinite ||
        production < 0 ||
        modele.lieu?.latitude != lieu.latitude ||
        modele.lieu?.longitude != lieu.longitude) {
      setState(() {
        _erreur = 'Veuillez calculer la production solaire.';
      });
      return;
    }

    setState(() {
      _chargement = true;
    });

    try {
      // Recuperation du tarif electrique.
      final tarif = await _service.recupererTarif();

      if (!mounted) return;

      final lieuActuel = Provider.of<LieuActuel>(context, listen: false).lieu;

      // Verifier que les donnees n'ont pas change.
      if (lieuActuel.latitude != lieu.latitude ||
          lieuActuel.longitude != lieu.longitude ||
          modele.productionAnnuelle != production ||
          modele.surface != surface ||
          modele.lieu?.latitude != lieu.latitude ||
          modele.lieu?.longitude != lieu.longitude) {
        setState(() {
          _chargement = false;
          _erreur = 'Les données ont changé. Relancez le calcul.';
        });
        return;
      }

      // Conversion du pourcentage en nombre decimal.
      final tauxDecimal = taux / 100;

      final energieAutoconsommee = calculerEnergieAutoconsommee(
        production,
        tauxDecimal,
      );

      final energieRevendue = calculerEnergieRevendue(production, tauxDecimal);

      final economies = calculerEconomiesAnnuelles(
        energieAutoconsommee,
        tarif.prixKwhTtc,
      );

      final revenus = calculerRevenusAnnuels(
        energieRevendue,
        tarifRachatSurplus,
      );

      final gain = calculerGainAnnuel(economies, revenus);

      final tempsRetour = calculerTempsRetour(cout, gain);

      setState(() {
        _tarif = tarif;
        _energieAutoconsommee = energieAutoconsommee;
        _energieRevendue = energieRevendue;
        _economies = economies;
        _revenus = revenus;
        _gainAnnuel = gain;
        _tempsRetour = tempsRetour;

        _lieuCalcule = lieu;
        _productionCalculee = production;
        _surfaceCalculee = surface;

        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur =
            'Impossible de récupérer le tarif électrique. '
            'Veuillez réessayer.';
        _chargement = false;
      });
    }
  }

  @override
  void dispose() {
    _coutController.dispose();
    _tauxController.dispose();
    _service.fermer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lieu = Provider.of<LieuActuel>(context).lieu;

    final modele = Provider.of<ProductionSolaireModele>(context);

    final memeLieu =
        modele.lieu?.latitude == lieu.latitude &&
        modele.lieu?.longitude == lieu.longitude;

    final productionDisponible =
        modele.productionAnnuelle != null &&
        modele.puissanceCrete != null &&
        modele.surface != null &&
        memeLieu;

    final resultatValide =
        productionDisponible &&
        _gainAnnuel != null &&
        _lieuCalcule?.latitude == lieu.latitude &&
        _lieuCalcule?.longitude == lieu.longitude &&
        _productionCalculee == modele.productionAnnuelle &&
        _surfaceCalculee == modele.surface;

    return Scaffold(
      appBar: AppBar(title: const Text('Rentabilité financière')),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              // Localisation.
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.green),
                  title: const Text('Lieu sélectionné'),
                  subtitle: Text(lieu.nom),
                ),
              ),

              const SizedBox(height: 20),

              if (!productionDisponible)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Veuillez d’abord calculer la production '
                      'solaire pour le lieu sélectionné '
                      'dans l’onglet Solaire.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else ...[
                // Informations de production solaire.
                Card(
                  color: Colors.green.shade50,

                  child: Padding(
                    padding: const EdgeInsets.all(20.0),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.solar_power,
                          color: Colors.green,
                          size: 40,
                        ),

                        const SizedBox(height: 12),

                        const Text('Production annuelle'),

                        Text(
                          '${modele.productionAnnuelle!.toStringAsFixed(2)}'
                          ' kWh/an',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),

                        const Divider(),

                        Text(
                          'Puissance : '
                          '${modele.puissanceCrete!.toStringAsFixed(2)} kWc',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Surface : '
                          '${modele.surface!.toStringAsFixed(2)} m²',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Hypothèses financières',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                // Cout de l'installation.
                TextField(
                  controller: _coutController,
                  enabled: !_chargement,

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  decoration: const InputDecoration(
                    labelText: 'Coût de votre devis',
                    suffixText: '€',
                    prefixIcon: Icon(Icons.euro),
                    border: OutlineInputBorder(),
                  ),

                  onChanged: (valeur) {
                    setState(() {
                      _effacerResultats();
                    });
                  },
                ),

                TextButton(
                  onPressed: _chargement
                      ? null
                      : () {
                          setState(() {
                            _coutController.text = calculerCoutInstallation(
                              modele.puissanceCrete!,
                            ).toStringAsFixed(2);

                            _effacerResultats();
                          });
                        },
                  child: const Text('Utiliser le coût de référence'),
                ),

                const SizedBox(height: 16),

                // Taux d'autoconsommation.
                TextField(
                  controller: _tauxController,
                  enabled: !_chargement,

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  decoration: const InputDecoration(
                    labelText: 'Taux d’autoconsommation',
                    suffixText: '%',
                    prefixIcon: Icon(Icons.bolt),
                    border: OutlineInputBorder(),
                  ),

                  onChanged: (valeur) {
                    setState(() {
                      _effacerResultats();
                    });
                  },
                ),

                const SizedBox(height: 12),

                const Text(
                  'Part de l’électricité produite que vous '
                  'consommez directement (entre 0 et 100 %).',
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _chargement ? null : _calculer,
                  child: const Text('Calculer la rentabilité'),
                ),

                const SizedBox(height: 20),

                if (_chargement)
                  const Center(child: CircularProgressIndicator()),

                if (_erreur.isNotEmpty)
                  Text(_erreur, style: const TextStyle(color: Colors.red)),

                // Affichage des resultats financiers.
                if (resultatValide)
                  Card(
                    color: Colors.green.shade50,

                    child: Padding(
                      padding: const EdgeInsets.all(20.0),

                      child: Column(
                        children: [
                          const Icon(
                            Icons.savings,
                            color: Colors.green,
                            size: 40,
                          ),

                          const SizedBox(height: 12),

                          const Text('Gain annuel estimé'),

                          Text(
                            '${_gainAnnuel!.toStringAsFixed(2)} €/an',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),

                          const Divider(),

                          const Text(
                            'Temps de retour sur investissement',
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            _tempsRetour == null
                                ? 'Non amortissable'
                                : '${_tempsRetour!.toStringAsFixed(2)} ans',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Divider(),

                          const Text('Énergie autoconsommée'),

                          Text(
                            '${_energieAutoconsommee!.toStringAsFixed(2)}'
                            ' kWh/an',
                          ),

                          const SizedBox(height: 12),

                          const Text('Énergie revendue'),

                          Text(
                            '${_energieRevendue!.toStringAsFixed(2)}'
                            ' kWh/an',
                          ),

                          const SizedBox(height: 12),

                          const Text('Économies annuelles'),

                          Text('${_economies!.toStringAsFixed(2)} €/an'),

                          const SizedBox(height: 12),

                          const Text('Revenus de la revente'),

                          Text('${_revenus!.toStringAsFixed(2)} €/an'),

                          const Divider(),

                          const Text('Prix du kWh TTC'),

                          Text(
                            '${_tarif!.prixKwhTtc.toStringAsFixed(4)} €/kWh',
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // Sources et hypotheses.
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          'Sources et hypothèses',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Prix de l’électricité : CRE, '
                          'option Base, abonnement de 6 kVA.',
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Données récupérées via '
                          'l’API tabulaire de data.gouv.fr.',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Coût de référence : '
                          '${coutInstallationParKwc.toStringAsFixed(0)}'
                          ' €/kWc (référence du sujet, 2026).',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Hypothèse de rachat du surplus : '
                          '${tarifRachatSurplus.toStringAsFixed(3)} €/kWh.',
                        ),

                        const SizedBox(height: 8),

                        const Text('Production solaire : NASA POWER.'),

                        const Divider(),

                        const Text(
                          'Simulation utilisant les tarifs '
                          'résidentiels français, quel que soit '
                          'le lieu sélectionné.',
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Estimation à prix constants, sans '
                          'dégradation des panneaux, frais '
                          'd’entretien ou fiscalité. Le calcul '
                          'suppose un tarif de rachat constant '
                          'et ne tient pas compte des conditions '
                          'd’éligibilité ni de la durée du contrat.',
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Le tarif CRE est sélectionné parmi '
                          'les tarifs sans date de fin renseignée.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
