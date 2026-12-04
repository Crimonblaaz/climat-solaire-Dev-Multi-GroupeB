import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_solaire/models/lieu.dart';
import 'package:climat_solaire/services/nasa_solaire_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final lieu = Lieu(nom: 'Orléans', latitude: 47.9028, longitude: 1.9093);

  final Map<String, dynamic> jsonData = {
    'properties': {
      'parameter': {
        'ALLSKY_SFC_SW_DWN': {
          'JAN': 1.074,
          'FEB': 1.909,
          'MAR': 3.138,
          'APR': 4.5662,
          'MAY': 5.341,
          'JUN': 5.9023,
          'JUL': 5.8387,
          'AUG': 5.0275,
          'SEP': 3.9439,
          'OCT': 2.3244,
          'NOV': 1.2986,
          'DEC': 0.9079,
          'ANN': 3.4457,
        },
      },
    },
  };

  // Utiliser un cache vide avant chaque test.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Tests du service NASA POWER', () {
    test('Reponse HTTP 200 valide', () async {
      final client = MockClient((requete) async {
        return http.Response(json.encode(jsonData), 200);
      });

      final service = NasaSolaireService(client: client);
      addTearDown(service.fermer);

      final resultat = await service.recupererEnsoleillement(lieu);

      expect(resultat.moyenneAnnuelle, 3.4457);
      expect(resultat.valeursMensuelles.length, 12);
      expect(service.depuisCache, false);
    });

    test('Erreur HTTP 404', () async {
      final client = MockClient((requete) async {
        return http.Response('Not Found', 404);
      });

      final service = NasaSolaireService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererEnsoleillement(lieu), throwsException);
    });

    test('Erreur HTTP 500', () async {
      final client = MockClient((requete) async {
        return http.Response('Internal Server Error', 500);
      });

      final service = NasaSolaireService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererEnsoleillement(lieu), throwsException);
    });

    test('Reponse JSON invalide', () async {
      final client = MockClient((requete) async {
        return http.Response('JSON invalide', 200);
      });

      final service = NasaSolaireService(client: client);
      addTearDown(service.fermer);

      await expectLater(
        service.recupererEnsoleillement(lieu),
        throwsA(isA<FormatException>()),
      );
    });
    test('Le cache evite une deuxieme requete HTTP', () async {
      int nombreRequetes = 0;

      final client = MockClient((requete) async {
        nombreRequetes++;

        return http.Response(json.encode(jsonData), 200);
      });

      final service = NasaSolaireService(client: client);
      addTearDown(service.fermer);

      // Premier appel : récupération depuis la NASA.
      final premierResultat = await service.recupererEnsoleillement(lieu);

      expect(service.depuisCache, false);
      expect(nombreRequetes, 1);

      // Deuxième appel : récupération depuis le cache.
      final deuxiemeResultat = await service.recupererEnsoleillement(lieu);

      expect(service.depuisCache, true);
      expect(nombreRequetes, 1);

      expect(deuxiemeResultat.moyenneAnnuelle, premierResultat.moyenneAnnuelle);
    });
    test('Donnees NASA indisponibles', () async {
      final donneesInvalides = json.decode(json.encode(jsonData));

      donneesInvalides['properties']['parameter']['ALLSKY_SFC_SW_DWN']['ANN'] =
          -999.0;

      final client = MockClient((requete) async {
        return http.Response(json.encode(donneesInvalides), 200);
      });

      final service = NasaSolaireService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererEnsoleillement(lieu), throwsException);
    });
  });
}
