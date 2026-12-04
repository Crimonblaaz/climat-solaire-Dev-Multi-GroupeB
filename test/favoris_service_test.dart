import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_solaire/models/lieu.dart';
import 'package:climat_solaire/services/favoris_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final orleans = Lieu(nom: 'Orléans', latitude: 47.9028, longitude: 1.9093);

  final paris = Lieu(nom: 'Paris', latitude: 48.8566, longitude: 2.3522);

  final lyon = Lieu(nom: 'Lyon', latitude: 45.7640, longitude: 4.8357);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Tests du service des favoris', () {
    test('Aucun favori sauvegarde', () async {
      final service = FavorisService();

      final favoris = await service.recupererFavoris();

      expect(favoris, isEmpty);
    });

    test('Sauvegarder et recuperer un favori', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans]);

      final favoris = await service.recupererFavoris();

      expect(favoris.length, 1);
      expect(favoris.first.nom, 'Orléans');
      expect(favoris.first.latitude, 47.9028);
      expect(favoris.first.longitude, 1.9093);
    });

    test('Sauvegarder plusieurs favoris', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans, paris, lyon]);

      final favoris = await service.recupererFavoris();

      expect(favoris.length, 3);
      expect(favoris[0].nom, 'Orléans');
      expect(favoris[1].nom, 'Paris');
      expect(favoris[2].nom, 'Lyon');
    });

    test('Recuperer les favoris avec une nouvelle instance', () async {
      final premierService = FavorisService();

      await premierService.sauvegarderFavoris([orleans, paris]);

      final deuxiemeService = FavorisService();

      final favoris = await deuxiemeService.recupererFavoris();

      expect(favoris.length, 2);
      expect(favoris[0].nom, 'Orléans');
      expect(favoris[1].nom, 'Paris');
    });

    test('Supprimer un favori', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans, paris]);

      final favoris = await service.recupererFavoris();

      favoris.removeAt(0);

      await service.sauvegarderFavoris(favoris);

      final favorisRestants = await service.recupererFavoris();

      expect(favorisRestants.length, 1);
      expect(favorisRestants.first.nom, 'Paris');
    });

    test('Supprimer tous les favoris', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans, paris]);

      await service.sauvegarderFavoris([]);

      final favoris = await service.recupererFavoris();

      expect(favoris, isEmpty);
    });

    test('Remplacer la liste des favoris', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans]);

      await service.sauvegarderFavoris([lyon]);

      final favoris = await service.recupererFavoris();

      expect(favoris.length, 1);
      expect(favoris.first.nom, 'Lyon');
    });

    test('Donnees JSON invalides', () async {
      SharedPreferences.setMockInitialValues({
        'favoris': <String>['JSON invalide'],
      });

      final service = FavorisService();

      await expectLater(
        service.recupererFavoris(),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
