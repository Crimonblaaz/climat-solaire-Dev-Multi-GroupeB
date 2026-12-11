import 'package:flutter_test/flutter_test.dart';
import 'package:climat_solaire/services/service_nasa_power.dart';

const jsonFaux = '''
{ "properties": { "parameter": { "T2M": {
  "198101": 5.0, "198113": 11.0, "198213": 12.5, "198313": -999.0
} } } }
''';

void main() {
  final service = ServiceNasaPower();

  group('lecture NASA POWER', () {
    test('garde seulement les moyennes annuelles valides', () {
      final resultats = service.lireTemperatures(jsonFaux);

      expect(resultats.length, 2); // TROU : verifier qu'il y a 2 resultats valides (1981, 1982)
    });

    test('lit bien l annee et la temperature', () {
      final resultats = service.lireTemperatures(jsonFaux);

      expect(resultats.first.annee, 1981);
      expect(resultats.first.temperature, 11.0);
    });

    test('ignore la valeur -999 (donnee manquante)', () {
      final resultats = service.lireTemperatures(jsonFaux);

      expect(resultats.any((r) => r.annee == 1983), false); // TROU : verifier que l'annee 1983 n'est pas dans les resultats
    });
  });
}