import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:climat_solaire/models/lieu.dart';
import 'package:climat_solaire/services/service_firms.dart';

const csvFaux =
    'latitude,longitude,brightness,scan,track,acq_date,acq_time,satellite,instrument,confidence,version,bright_t31,frp,daynight\n'
    '47.9,1.9,330.0,1.0,1.0,2026-07-01,1230,Terra,MODIS,80,6.1NRT,300.0,25.5,D\n'
    '47.8,1.8,340.0,1.0,1.0,2026-07-02,1300,Terra,MODIS,90,6.1NRT,305.0,40.0,D';

void main() {
  final orleans = Lieu(nom: 'Orleans', latitude: 47.9, longitude: 1.9);

  group('ServiceFirms', () {
    test('10 jours = 2 requetes, 4 feux au total', () async {
      var nbRequetes = 0;
      final faux = MockClient((requete) async {
        nbRequetes++;
        return http.Response(csvFaux, 200);
      });
      final service = ServiceFirms(client: faux);

      final feux = await service.feux(orleans, 50, DateTime(2026, 7, 1), 10, 'CLE_ALEATOIRE'); 

      expect(nbRequetes, 2);
      expect(feux.length, 4);
    });

    test('erreur 500 -> exception', () async {
      final faux = MockClient((requete) async => http.Response('erreur', 500));
      final service = ServiceFirms(client: faux);

      expect(
        service.feux(orleans, 50, DateTime(2026, 7, 1), 5, 'CLE_ALEATOIRE'),
        throwsException,
      );
    });
  });
}