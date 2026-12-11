import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lieu.dart';


class ServiceNominatim { // Classe pour interagir avec l'API Nominatim 
  final http.Client _client; 
  ServiceNominatim({http.Client? client}) : _client = client ?? http.Client(); 


  Future<List<Lieu>> chercherLieux(String texte) async { //cherche des lieux en fonction du texte fourni
    final adresse = Uri.https('nominatim.openstreetmap.org', '/search', { //construction de l'URL pour la requête
      'q': texte,
      'format': 'json',
      'limit': '5', //limite le nombre de résultats à 5
    });

    final reponse = await _client.get(adresse, headers: { //recupération de la réponse de Nominatim
      'User-Agent': 'ClimatSolaire/1.0'});
  


    if (reponse.statusCode != 200) { //si le code de statut n'est pas 200(echec) on lance une exception
      throw Exception('Erreur lors de la récupération des lieux : ${reponse.statusCode}');
  }

  final liste = jsonDecode(reponse.body) as List;
  final resultats = <Lieu>[];
  for (final element in liste) {
    resultats.add(Lieu(
      nom: element['display_name'],
      latitude: double.parse(element['lat']),
      longitude: double.parse(element['lon']),
    ));
  }
  return resultats;
}
}