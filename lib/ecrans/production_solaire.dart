import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lieu.dart';
import '../models/lieu_actuel.dart';
import '../models/ensoleillement.dart';
import '../services/nasa_solaire_service.dart';
import '../calculs/calcul_solaire.dart';

class EcranProductionSolaire extends StatefulWidget {
  const EcranProductionSolaire({super.key});

  @override
  State<EcranProductionSolaire> createState() =>
      _EcranProductionSolaireState();
}

class _EcranProductionSolaireState
    extends State<EcranProductionSolaire> {

  final TextEditingController _surfaceController =
      TextEditingController(text: '15');

  final NasaSolaireService _service = NasaSolaireService();

  bool _chargement = false;
  String _erreur = '';

  double? _production;
  double? _puissance;
  Lieu? _lieuCalcule;

  Future<void> _calculer(Lieu lieu) async {
    final surface = double.tryParse(
      _surfaceController.text.replaceAll(',', '.'),
    );

    if (surface == null || !surface.isFinite || surface <= 0) {
      setState(() {
        _erreur = 'Veuillez saisir une surface valide.';
        _production = null;
        _puissance = null;
      });
      return;
    }

    setState(() {
      _chargement = true;
      _erreur = '';
      _production = null;
      _puissance = null;
      _lieuCalcule = lieu;
    });

    try {
  final Ensoleillement donnees =
      await _service.recupererEnsoleillement(lieu);

  // Vérifier que l'écran est toujours actif.
  if (!mounted) return;

  // Informer l'utilisateur si les données viennent du cache.
  if (_service.depuisCache) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Données récupérées depuis le cache'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  if (donnees.moyenneAnnuelle < 0) {
    throw Exception('Données solaires indisponibles.');
  }

      final production = calculerProductionAnnuelle(
        donnees.moyenneAnnuelle,
        surface,
      );

      final puissance = calculerPuissanceCrete(surface);

      if (!mounted) return;

      setState(() {
        _production = production;
        _puissance = puissance;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = 'Impossible de calculer la production. '
            'Veuillez réessayer.';
        _chargement = false;
      });
    }
  }

  @override
  void dispose() {
    _surfaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lieu = Provider.of<LieuActuel>(context).lieu;

    final memeLieu =
        _lieuCalcule?.latitude == lieu.latitude &&
        _lieuCalcule?.longitude == lieu.longitude;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Production solaire'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Lieu : ${lieu.nom}',
                style: const TextStyle(fontSize: 22),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: _surfaceController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                decoration: const InputDecoration(
                  labelText: 'Surface des panneaux (m²)',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _chargement
                    ? null
                    : () => _calculer(lieu),
                child: const Text('Calculer la production'),
              ),

              const SizedBox(height: 20),

              if (_chargement)
                const Center(
                  child: CircularProgressIndicator(),
                ),

              if (_erreur.isNotEmpty)
                Text(
                  _erreur,
                  style: const TextStyle(color: Colors.red),
                ),

              if (_production != null && memeLieu)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Puissance : '
                          '${_puissance!.toStringAsFixed(2)} kWc',
                          style: const TextStyle(fontSize: 18),
                        ),

                        const SizedBox(height: 15),

                        const Text('Production annuelle estimée'),

                        Text(
                          '${_production!.toStringAsFixed(2)} kWh/an',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              const Text('Rendement des panneaux : 20 %'),
              const Text('Ratio de performance : 80 %'),
              const Text('Hypothèse : surface horizontale'),
              const Text('Source : NASA POWER'),
            ],
          ),
        ),
      ),
    );
  }
}