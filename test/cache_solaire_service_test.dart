import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_solaire/models/lieu.dart';
import 'package:climat_solaire/services/cache_solaire_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final orleans = Lieu(nom: 'Orléans', latitude: 47.9028, longitude: 1.9093);

  final paris = Lieu(nom: 'Paris', latitude: 48.8566, longitude: 2.3522);

  final cache = CacheSolaireService();

  const donnees = '{"ANN": 3.4457}';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Tests du cache solaire', () {
    test('Cache vide', () async {
      final resultat = await cache.recuperer(orleans);

      expect(resultat, isNull);
    });

    test('Sauvegarde et recuperation des donnees', () async {
      await cache.sauvegarder(orleans, donnees);

      final resultat = await cache.recuperer(orleans);

      expect(resultat, donnees);
    });

    test('Suppression des donnees', () async {
      await cache.sauvegarder(orleans, donnees);

      await cache.supprimer(orleans);

      final resultat = await cache.recuperer(orleans);

      expect(resultat, isNull);
    });

    test('Separation du cache entre deux villes', () async {
      await cache.sauvegarder(orleans, donnees);

      final resultat = await cache.recuperer(paris);

      expect(resultat, isNull);
    });

    test('Expiration du cache apres 30 jours', () async {
      final ancienneDate = DateTime.now().subtract(const Duration(days: 31));

      SharedPreferences.setMockInitialValues({
        'solaire_47.9028_1.9093': donnees,
        'solaire_47.9028_1.9093_date': ancienneDate.toIso8601String(),
      });

      final resultat = await cache.recuperer(orleans);

      expect(resultat, isNull);
    });

    test('Date de sauvegarde invalide', () async {
      SharedPreferences.setMockInitialValues({
        'solaire_47.9028_1.9093': donnees,
        'solaire_47.9028_1.9093_date': 'date invalide',
      });

      final resultat = await cache.recuperer(orleans);

      expect(resultat, isNull);
    });
  });
}
