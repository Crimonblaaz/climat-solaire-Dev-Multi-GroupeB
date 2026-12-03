import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lieu_actuel.dart';
import '../models/lieu.dart';
import '../services/service_nominatim.dart';


class EcranRecherche extends StatefulWidget {
  const EcranRecherche({super.key});

  @override
  State<EcranRecherche> createState() => _EcranRechercheState();
}

class _EcranRechercheState extends State<EcranRecherche> {
  final _controller = TextEditingController(); //contrôleur pour récupérer le texte saisi dans le champ de recherche
  final _service = ServiceNominatim(); 
  List<Lieu> _resultats = []; 
  bool _chargement = false; //indique si la recherche est en cours
  String? _erreur; 

  @override
  void dispose() { //libère les ressources utilisées par le contrôleur lorsque l'écran est détruit
    _controller.dispose();
    super.dispose();
  }

  Future<void> _chercher() async{
    setState(() {
      _chargement = true; //indique que la recherche est en cours
      _erreur = null; //réinitialise l'erreur
    });
    try {
      final liste = await _service.chercherLieux( _controller.text); 
      setState(() {
        _resultats = liste; //met à jour la liste des résultats
        _chargement = false; //indique que la recherche est terminée
      });
    } catch (e) {
      setState(() {
        _erreur = "Recherche impossible";
        _chargement = false; //indique que la recherche est terminée
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title : const Text('Rechercher')),
      body: Column(
        children: [
          TextField(controller: _controller,),
          ElevatedButton(onPressed: _chercher, child: const Text("Chercher")),
          if (_chargement) const CircularProgressIndicator(), //on met une barre de progression pour voir ou en est la recherche
          if (_erreur != null) Text(_erreur!),
          Expanded(
            child: ListView.builder(
              itemCount: _resultats.length, // le nb d'élément affiché par ListView = le nb de resultat renvoyé par Nominatim jusqu'a la limite
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_resultats[index].nom),
                  onTap: () {
                    Provider.of<LieuActuel>(context, listen: false).changerLieu(_resultats[index]); //on change le lieu actuel avec le lieu sélectionné
                    Navigator.pop(context); //on revient à l'écran principal
                  },
                );
              }
            ),
          )
        ],
      ),
    );


  }
}