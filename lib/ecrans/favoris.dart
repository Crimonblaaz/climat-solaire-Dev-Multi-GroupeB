import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lieu_actuel.dart';
import '../models/favoris_modele.dart';

class EcranFavoris extends StatelessWidget {
  const EcranFavoris({super.key});

  @override
  Widget build(BuildContext context) {
    final lieuActuel = Provider.of<LieuActuel>(context);
    final modele = Provider.of<FavorisModele>(context);

    final lieu = lieuActuel.lieu;
    final favoris = modele.favoris;

    final dejaFavori = modele.estFavori(lieu);

    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              // Affichage du lieu actuellement selectionne.
              Card(
                color: Colors.green.shade50,

                child: Padding(
                  padding: const EdgeInsets.all(20.0),

                  child: Column(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.green,
                        size: 40,
                      ),

                      const SizedBox(height: 12),

                      const Text('Lieu actuellement sélectionné'),

                      const SizedBox(height: 8),

                      Text(
                        lieu.nom,
                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Latitude : '
                        '${lieu.latitude.toStringAsFixed(4)}',
                      ),

                      Text(
                        'Longitude : '
                        '${lieu.longitude.toStringAsFixed(4)}',
                      ),

                      const SizedBox(height: 16),

                      ElevatedButton.icon(
                        onPressed:
                            modele.chargement ||
                                !modele.favorisCharges ||
                                dejaFavori
                            ? null
                            : () async {
                                await modele.ajouterFavori(lieu);
                              },

                        icon: Icon(dejaFavori ? Icons.star : Icons.star_border),

                        label: Text(
                          dejaFavori
                              ? 'Déjà dans vos favoris'
                              : 'Ajouter aux favoris',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Titre de la liste des favoris.
              Text(
                'Mes lieux favoris (${favoris.length})',

                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              // Indicateur de chargement.
              if (modele.chargement)
                const Center(child: CircularProgressIndicator()),

              // Affichage des erreurs.
              if (modele.erreur.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(8.0),

                  child: Text(
                    modele.erreur,

                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              // Possibilite de charger ou recharger les favoris.
              if (!modele.favorisCharges && !modele.chargement)
                ElevatedButton(
                  onPressed: () async {
                    await modele.chargerFavoris();
                  },

                  child: Text(
                    modele.erreur.isEmpty ? 'Charger les favoris' : 'Réessayer',
                  ),
                ),

              // Message lorsque la liste est vide.
              if (modele.favorisCharges &&
                  favoris.isEmpty &&
                  !modele.chargement)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),

                    child: Column(
                      children: [
                        Icon(Icons.star_border, size: 48, color: Colors.grey),

                        SizedBox(height: 12),

                        Text(
                          'Vous n’avez encore aucun favori.',
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 8),

                        Text(
                          'Ajoutez le lieu actuellement '
                          'sélectionné pour le retrouver '
                          'rapidement.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

              // Affichage des lieux sauvegardes.
              if (modele.favorisCharges)
                for (final favori in favoris)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.star, color: Colors.orange),

                      title: Text(favori.nom),

                      subtitle: Text(
                        'Latitude : '
                        '${favori.latitude.toStringAsFixed(4)}\n'
                        'Longitude : '
                        '${favori.longitude.toStringAsFixed(4)}',
                      ),

                      // Selectionner un lieu favori.
                      onTap: modele.chargement
                          ? null
                          : () {
                              lieuActuel.changerLieu(favori);

                              Navigator.pop(context);
                            },

                      // Supprimer un favori.
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),

                        tooltip: 'Supprimer ce favori',

                        onPressed: modele.chargement
                            ? null
                            : () async {
                                await modele.supprimerFavori(favori);
                              },
                      ),
                    ),
                  ),

              const SizedBox(height: 20),

              if (modele.favorisCharges && favoris.isNotEmpty)
                const Text(
                  'Appuyez sur un favori pour sélectionner '
                  'ce lieu dans les quatre fonctionnalités '
                  'de l’application.',

                  textAlign: TextAlign.center,

                  style: TextStyle(color: Colors.grey),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
