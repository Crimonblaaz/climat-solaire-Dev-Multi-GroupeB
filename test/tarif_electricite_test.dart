import 'package:flutter_test/flutter_test.dart';

import 'package:climat_solaire/models/tarif_electricite.dart';

void main() {
  final Map<String, dynamic> jsonData = {
    '__id': 112,
    'DATE_DEBUT': '2026-01-08',
    'DATE_FIN': null,
    'P_SOUSCRITE': 6,
    'PART_FIXE_HT': 143.28,
    'PART_FIXE_TTC': 190.81,
    'PART_VARIABLE_HT': 0.1361,
    'PART_VARIABLE_TTC': 0.2001,
  };

  group('Tests du modele TarifElectricite', () {
    test('Lecture de la puissance souscrite', () {
      final tarif = TarifElectricite.fromJson(jsonData);

      expect(tarif.puissanceSouscrite, 6);
    });

    test('Lecture du prix du kWh TTC', () {
      final tarif = TarifElectricite.fromJson(jsonData);

      expect(tarif.prixKwhTtc, 0.2001);
    });

    test('Lecture de la date de debut brute', () {
      final tarif = TarifElectricite.fromJson(jsonData);

      expect(tarif.dateDebut, '2026-01-08');
    });

    test('Tarif sans date de fin', () {
      final tarif = TarifElectricite.fromJson(jsonData);

      expect(tarif.dateFin, isNull);
    });

    test('Lecture d un ancien tarif', () {
      final Map<String, dynamic> ancienJson = {
        'DATE_DEBUT': '2026-01-02',
        'DATE_FIN': '2026-07-31',
        'P_SOUSCRITE': 6,
        'PART_VARIABLE_TTC': 0.1940,
      };

      final tarif = TarifElectricite.fromJson(ancienJson);

      expect(tarif.dateFin, '2026-07-31');
      expect(tarif.prixKwhTtc, 0.1940);
    });
  });
}
