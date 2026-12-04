import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:climat_solaire/services/cre_service.dart';

void main() {
  final Map<String, dynamic> jsonData = {
    'data': [
      {
        'DATE_DEBUT': '2026-01-02',
        'DATE_FIN': '2026-07-31',
        'P_SOUSCRITE': 6,
        'PART_VARIABLE_TTC': 0.1940,
      },
      {
        'DATE_DEBUT': '2026-01-08',
        'DATE_FIN': null,
        'P_SOUSCRITE': 6,
        'PART_VARIABLE_TTC': 0.2001,
      },
    ],
  };

  group('Tests du service CRE', () {
    test('Reponse HTTP 200 et selection du tarif actuel', () async {
      final client = MockClient((requete) async {
        return http.Response(json.encode(jsonData), 200);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      final tarif = await service.recupererTarif();

      expect(tarif.prixKwhTtc, 0.2001);
      expect(tarif.puissanceSouscrite, 6);
      expect(tarif.dateFin, isNull);
    });

    test('Erreur HTTP 404', () async {
      final client = MockClient((requete) async {
        return http.Response('Not Found', 404);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererTarif(), throwsException);
    });

    test('Erreur HTTP 500', () async {
      final client = MockClient((requete) async {
        return http.Response('Internal Server Error', 500);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererTarif(), throwsException);
    });

    test('Reponse JSON invalide', () async {
      final client = MockClient((requete) async {
        return http.Response('JSON invalide', 200);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      await expectLater(
        service.recupererTarif(),
        throwsA(isA<FormatException>()),
      );
    });

    test('Aucun tarif disponible', () async {
      final client = MockClient((requete) async {
        return http.Response('{"data": []}', 200);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererTarif(), throwsException);
    });

    test('Prix du kWh invalide', () async {
      final Map<String, dynamic> donneesInvalides = {
        'data': [
          {
            'DATE_DEBUT': '2026-01-08',
            'DATE_FIN': null,
            'P_SOUSCRITE': 6,
            'PART_VARIABLE_TTC': -0.2001,
          },
        ],
      };

      final client = MockClient((requete) async {
        return http.Response(json.encode(donneesInvalides), 200);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererTarif(), throwsException);
    });
    test('Plusieurs tarifs electriques possibles', () async {
      final Map<String, dynamic> donnees = {
        'data': [
          {
            'DATE_DEBUT': '2026-01-08',
            'DATE_FIN': null,
            'P_SOUSCRITE': 6,
            'PART_VARIABLE_TTC': 0.2001,
          },
          {
            'DATE_DEBUT': '2027-01-02',
            'DATE_FIN': null,
            'P_SOUSCRITE': 6,
            'PART_VARIABLE_TTC': 0.2100,
          },
        ],
      };

      final client = MockClient((requete) async {
        return http.Response(json.encode(donnees), 200);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererTarif(), throwsException);
    });
    test('Puissance souscrite incorrecte', () async {
      final Map<String, dynamic> donnees = {
        'data': [
          {
            'DATE_DEBUT': '2026-01-08',
            'DATE_FIN': null,
            'P_SOUSCRITE': 9,
            'PART_VARIABLE_TTC': 0.1985,
          },
        ],
      };

      final client = MockClient((requete) async {
        return http.Response(json.encode(donnees), 200);
      });

      final service = CreService(client: client);
      addTearDown(service.fermer);

      await expectLater(service.recupererTarif(), throwsException);
    });
  });
}
