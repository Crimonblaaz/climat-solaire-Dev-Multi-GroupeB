import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lieu_actuel.dart';
import '../models/production_solaire_modele.dart';

class EcranRentabilite extends StatelessWidget {
  const EcranRentabilite({super.key});

  @override
  Widget build(BuildContext context) {
    final lieu = Provider.of<LieuActuel>(context).lieu;

    final modele = Provider.of<ProductionSolaireModele>(context);

    final memeLieu =
        modele.lieu?.latitude == lieu.latitude &&
        modele.lieu?.longitude == lieu.longitude;

    return Scaffold(
      appBar: AppBar(title: const Text('Rentabilité financière')),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.green),
                  title: const Text('Lieu sélectionné'),
                  subtitle: Text(lieu.nom),
                ),
              ),

              const SizedBox(height: 20),

              if (modele.productionAnnuelle == null || !memeLieu)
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
              else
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

                        const Text('Puissance crête'),

                        Text(
                          '${modele.puissanceCrete!.toStringAsFixed(2)} kWc',
                        ),

                        const SizedBox(height: 12),

                        const Text('Surface des panneaux'),

                        Text('${modele.surface!.toStringAsFixed(2)} m²'),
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
