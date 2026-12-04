import 'package:flutter_test/flutter_test.dart';
import 'package:climat_solaire/models/ensoleillement.dart';

void main() {
  group('Tests du modele Ensoleillement', () {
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

    test('Recuperation de la moyenne annuelle', () {
      final resultat = Ensoleillement.fromJson(jsonData);

      expect(resultat.moyenneAnnuelle, 3.4457);
    });

    test('Recuperation des douze mois', () {
      final resultat = Ensoleillement.fromJson(jsonData);

      expect(resultat.valeursMensuelles.length, 12);
    });

    test('Recuperation de la valeur de janvier', () {
      final resultat = Ensoleillement.fromJson(jsonData);

      expect(resultat.valeursMensuelles['JAN'], 1.074);
    });

    test('Recuperation de la valeur de juillet', () {
      final resultat = Ensoleillement.fromJson(jsonData);

      expect(resultat.valeursMensuelles['JUL'], 5.8387);
    });

    test('Recuperation de la valeur de decembre', () {
      final resultat = Ensoleillement.fromJson(jsonData);

      expect(resultat.valeursMensuelles['DEC'], 0.9079);
    });
  });
}
