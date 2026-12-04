import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ensoleillement.dart';
import '../models/lieu.dart';
import 'cache_solaire_service.dart';

class NasaSolaireService {
  final CacheSolaireService _cache = CacheSolaireService();

  final http.Client _client;

  bool depuisCache = false;

  // Constructeur permettant d'utiliser un client HTTP simulé.
  NasaSolaireService({http.Client? client}) : _client = client ?? http.Client();

  Future<Ensoleillement> recupererEnsoleillement(Lieu lieu) async {
    depuisCache = false;

    // 1. Vérifier si les données existent dans le cache.
    final donneesCache = await _cache.recuperer(lieu);

    if (donneesCache != null) {
      try {
        final Map<String, dynamic> jsonData = json.decode(donneesCache);

        final ensoleillement = Ensoleillement.fromJson(jsonData);

        if (ensoleillement.moyenneAnnuelle < 0) {
          throw Exception('Données du cache invalides.');
        }

        depuisCache = true;

        return ensoleillement;
      } catch (e) {
        await _cache.supprimer(lieu);
      }
    }

    // 2. Construire l'URL de l'API NASA POWER.
    final url =
        'https://power.larc.nasa.gov/api/temporal/climatology/point'
        '?parameters=ALLSKY_SFC_SW_DWN'
        '&community=RE'
        '&longitude=${lieu.longitude}'
        '&latitude=${lieu.latitude}'
        '&format=JSON';

    // 3. Interroger l'API.
    final response = await _client.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);

      final ensoleillement = Ensoleillement.fromJson(jsonData);

      // 4. Vérifier la validité des données.
      if (ensoleillement.moyenneAnnuelle < 0) {
        throw Exception('Données solaires indisponibles.');
      }

      // 5. Sauvegarder les données dans le cache.
      await _cache.sauvegarder(lieu, response.body);

      return ensoleillement;
    } else {
      throw Exception(
        'Impossible de récupérer les données solaires : '
        '${response.statusCode}',
      );
    }
  }

  // Libérer les ressources du client HTTP.
  void fermer() {
    _client.close();
  }
}
