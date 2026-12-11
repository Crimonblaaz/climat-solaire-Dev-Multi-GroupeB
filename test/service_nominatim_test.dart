import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:climat_solaire/services/service_nominatim.dart';

// Ce que Nominatim renvoie : une liste, avec lat et lon en TEXTE
const jsonFaux = '''
[
  {"display_name": "Orleans, Loiret, France", "lat": "47.9029", "lon": "1.9093"},
  {"display_name": "Orleans, Massachusetts, USA", "lat": "41.7898", "lon": "-69.9695"}
]
''';

void main() {
  group('ServiceNominatim', () {
    test('lit les lieux de la reponse', () async {
      final faux = MockClient((requete) async => http.Response(jsonFaux, 200));
      final service = ServiceNominatim(client: faux);

      final lieux = await service.chercherLieux('orleans');

      expect(lieux.length, 2);
      expect(lieux.first.nom, 'Orleans, Loiret, France');
    });

    test('convertit lat et lon en nombres', () async {
      final faux = MockClient((requete) async => http.Response(jsonFaux, 200));
      final service = ServiceNominatim(client: faux);

      final lieux = await service.chercherLieux('orleans');

      expect(lieux.first.latitude, closeTo(47.9029, 0.0001));
      expect(lieux.first.longitude, closeTo(1.9093, 0.0001));
    });

    test('reponse vide -> liste vide', () async {
      final faux = MockClient((requete) async => http.Response('[]', 200));
      final service = ServiceNominatim(client: faux);

      final lieux = await service.chercherLieux('xyzxyz');

      expect(lieux, isEmpty);
    });

    test('erreur 500 -> exception', () async {
      final faux = MockClient((requete) async => http.Response('erreur', 500));
      final service = ServiceNominatim(client: faux);

      expect(service.chercherLieux('orleans'), throwsException);
    });
  });
}