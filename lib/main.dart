import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'ecrans/rechauffement.dart';
import 'ecrans/production_solaire.dart';
import 'ecrans/rentabilite.dart';
import 'ecrans/feux_foret.dart';
import 'ecrans/favoris.dart';

import 'models/lieu_actuel.dart';
import 'ecrans/recherche.dart';
import 'models/production_solaire_modele.dart';
import 'models/favoris_modele.dart';
import 'ecrans/carte.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => LieuActuel(),

      child: ChangeNotifierProvider(
        create: (context) => ProductionSolaireModele(),

        child: ChangeNotifierProvider(
          create: (context) {
            final modele = FavorisModele();

            modele.chargerFavoris();

            return modele;
          },

          child: const MonApp(),
        ),
      ),
    ),
  );
}

class MonApp extends StatelessWidget {
  const MonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false, //supprime le bandeau debug qui cache la loupe de recherche
      title: 'Climat et énergie solaire',
      home: EcranPrincipal(),
    );
  }
}

class EcranPrincipal extends StatefulWidget {
  const EcranPrincipal({super.key});

  @override
  State<EcranPrincipal> createState() => _EcranPrincipalState();
}

class _EcranPrincipalState extends State<EcranPrincipal> {
  int _index = 0;

  final List<Widget> _ecrans = const [
    // Liste des ecrans dans l'ordre de la navigation.
    EcranRechauffement(),
    EcranProductionSolaire(),
    EcranRentabilite(),
    EcranFeuxForet(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Provider.of<LieuActuel>(context).lieu.nom),
        actions: [
          IconButton(
            icon: const Icon(Icons.search), //logo loupe pour la recherche
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EcranRecherche()), //on lance la page de recherche quand on clique sur la loupe
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
            Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const EcranCarte()),
          );
        },
        ),
        ],),
      // Menu lateral pour acceder aux favoris et a l'accueil.
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,

          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.green),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Icon(Icons.solar_power, color: Colors.white, size: 48),

                  SizedBox(height: 12),

                  Text(
                    'Climat et énergie solaire',
                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Acces a l'ecran principal.
            ListTile(
              leading: const Icon(Icons.home),

              title: const Text('Accueil'),

              onTap: () {
                Navigator.pop(context);
              },
            ),

            // Acces a l'ecran de gestion des favoris.
            ListTile(
              leading: const Icon(Icons.star, color: Colors.orange),

              title: const Text('Mes favoris'),

              onTap: () {
                // Fermer le menu lateral.
                Navigator.pop(context);

                // Ouvrir l'ecran des favoris.
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EcranFavoris()),
                );
              },
            ),
          ],
        ),
      ),

      // Affichage de l'ecran selectionne.
      body: _ecrans[_index],

      // Barre de navigation en bas.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,

        onDestinationSelected: (int i) {
          setState(() {
            _index = i;
          });
        },

        destinations: const [
          NavigationDestination(icon: Icon(Icons.thermostat), label: 'Climat'),

          NavigationDestination(icon: Icon(Icons.wb_sunny), label: 'Solaire'),

          NavigationDestination(icon: Icon(Icons.euro), label: 'Rentabilité'),

          NavigationDestination(
            icon: Icon(Icons.local_fire_department),
            label: 'Feux',
          ),
        ],
      ),
    );
  }
}
