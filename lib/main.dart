import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ecrans/rechauffement.dart';
import 'ecrans/production_solaire.dart';
import 'ecrans/rentabilite.dart';
import 'ecrans/feux_foret.dart';
import 'models/lieu_actuel.dart';
import 'ecrans/recherche.dart';

void main() {
  runApp(ChangeNotifierProvider(create: (context) => LieuActuel(), child: const MonApp()));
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

  final List<Widget> _ecrans = const [ //liste des ecrans à afficher dans l'ordre de la barre de navigation
    EcranRechauffement(),
    EcranProductionSolaire(),
    EcranRentabilite(),
    EcranFeuxForet(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _ecrans[_index], appBar: AppBar(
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
        ],
      ),
      bottomNavigationBar: NavigationBar( //barre de navigation en bas
        selectedIndex: _index,
        onDestinationSelected: (int i) {
          setState(() {
            _index = i;
          });
        },
        destinations: const [ //barre de navigation 1 = ecran 1 de la liste...
          NavigationDestination(icon: Icon(Icons.thermostat), label: 'Climat'),
          NavigationDestination(icon: Icon(Icons.wb_sunny), label: 'Solaire'),
          NavigationDestination(icon: Icon(Icons.euro), label: 'Rentabilité'),
          NavigationDestination(
              icon: Icon(Icons.local_fire_department), label: 'Feux'),
        ],
      ),
    );
  }
}