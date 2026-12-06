import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lieu.dart';
import '../models/temperature_annuelle.dart';
import 'cache_temperature_service.dart';

class ServiceNasaPower {
  final http.Client _client;
  final CacheTemperatureService _cache = CacheTemperatureService();
  bool depuisCache = false; // pour savoir si la reponse vient du cache ou d'internet

  // on peut passer un faux client pour les tests
  ServiceNasaPower({http.Client? client}) : _client = client ?? http.Client();

  Future<List<TemperatureAnnuelle>> temperaturesAnnuelles(Lieu lieu) async {
    depuisCache = false;
    // on regarde si on a une reponse valide dans le cache
    final reponseCache = await _cache.recuperer(lieu);
    if (reponseCache != null) {
      depuisCache = true;
      return lireTemperatures(reponseCache);
    }
    
    // sinon on fait la requete HTTP
    final derniereAnnee = DateTime.now().year - 1;

    final adresse = Uri.https('power.larc.nasa.gov', '/api/temporal/monthly/point', {
      'parameters': 'T2M',
      'community': 'SB',
      'longitude' : '${lieu.longitude}',
      'latitude' : '${lieu.latitude}',
      'format' : 'JSON',
      'start' : '1981',
      'end' : '$derniereAnnee'
    });

    final reponse = await _client.get(adresse);

    if (reponse.statusCode != 200) {
      throw Exception('Erreur NASA POWER : ${reponse.statusCode}');
    }
    // on sauvegarde la reponse dans le cache
    await _cache.sauvegarder(lieu, reponse.body);
    return lireTemperatures(reponse.body);
    
  }

  List<TemperatureAnnuelle> lireTemperatures(String corps) { 
      final json = jsonDecode(corps);
      final valeurs = json['properties']['parameter']['T2M'] as Map<String, dynamic>;

      final resultats = <TemperatureAnnuelle>[];
      valeurs.forEach((cle, valeur) {
        final annee = int.parse(cle.substring(0, 4)); // "198101" => 1981
        final mois = int.parse(cle.substring(4)); // "198101" => 01
        if(mois == 13 && valeur != -999.0){
          resultats.add(TemperatureAnnuelle(annee: annee, temperature: valeur.toDouble()));
        }
      });

      
      resultats.sort((a, b) => a.annee.compareTo(b.annee)); //on trie les résultats par année
      return resultats;
   }
}