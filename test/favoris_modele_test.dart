import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_solaire/models/lieu.dart';
import 'package:climat_solaire/models/favoris_modele.dart';
import 'package:climat_solaire/services/favoris_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final orleans = Lieu(nom: 'Orléans', latitude: 47.9028, longitude: 1.9093);

  final paris = Lieu(nom: 'Paris', latitude: 48.8566, longitude: 2.3522);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Tests du modele des favoris', () {
    // Test 1
    test('Etat initial du modele', () {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      expect(modele.favoris, isEmpty);
      expect(modele.chargement, false);
      expect(modele.favorisCharges, false);
      expect(modele.erreur, isEmpty);
    });

    // Test 2
    test('Charger les favoris sauvegardes', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans, paris]);

      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();

      expect(modele.favoris.length, 2);
      expect(modele.favoris[0].nom, 'Orléans');
      expect(modele.favoris[1].nom, 'Paris');
      expect(modele.chargement, false);
      expect(modele.favorisCharges, true);
    });

    // Test 3
    test('Ajouter un favori', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);

      expect(modele.favoris.length, 1);
      expect(modele.favoris.first.nom, 'Orléans');
      expect(modele.erreur, isEmpty);
    });

    // Test 4
    test('Ajouter plusieurs favoris', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);
      await modele.ajouterFavori(paris);

      expect(modele.favoris.length, 2);
    });

    // Test 5
    test('Verifier si un lieu est favori', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);

      expect(modele.estFavori(orleans), true);
      expect(modele.estFavori(paris), false);
    });

    // Test 6
    test('Empecher les doublons', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);
      await modele.ajouterFavori(orleans);

      expect(modele.favoris.length, 1);

      expect(modele.erreur, 'Ce lieu est déjà dans vos favoris.');
    });

    // Test 7
    test('Meme lieu avec un nom different', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      final autreNom = Lieu(
        nom: 'Orléans France',
        latitude: 47.9028,
        longitude: 1.9093,
      );

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);
      await modele.ajouterFavori(autreNom);

      expect(modele.favoris.length, 1);
    });

    // Test 8
    test('Supprimer un favori', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);
      await modele.ajouterFavori(paris);

      await modele.supprimerFavori(orleans);

      expect(modele.favoris.length, 1);
      expect(modele.favoris.first.nom, 'Paris');
      expect(modele.estFavori(orleans), false);
    });

    // Test 9
    test('Verifier la sauvegarde apres ajout', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);

      final service = FavorisService();

      final favorisSauvegardes = await service.recupererFavoris();

      expect(favorisSauvegardes.length, 1);
      expect(favorisSauvegardes.first.nom, 'Orléans');
    });

    // Test 10
    test('Verifier la sauvegarde apres suppression', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();
      await modele.ajouterFavori(orleans);
      await modele.ajouterFavori(paris);

      await modele.supprimerFavori(orleans);

      final service = FavorisService();

      final favorisSauvegardes = await service.recupererFavoris();

      expect(favorisSauvegardes.length, 1);
      expect(favorisSauvegardes.first.nom, 'Paris');
    });

    // Test 11
    test('Verifier notifyListeners', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();

      int notifications = 0;

      modele.addListener(() {
        notifications++;
      });

      await modele.ajouterFavori(orleans);

      expect(notifications, 2);
    });

    // Test 12
    test('Erreur lors du chargement des favoris', () async {
      SharedPreferences.setMockInitialValues({
        'favoris': <String>['JSON invalide'],
      });

      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();

      expect(modele.favoris, isEmpty);
      expect(modele.chargement, false);
      expect(modele.favorisCharges, false);

      expect(modele.erreur, 'Impossible de récupérer les favoris.');
    });

    // Test 13
    test('Ajout interdit avant le chargement', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans]);

      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.ajouterFavori(paris);

      expect(modele.favorisCharges, false);
      expect(modele.favoris, isEmpty);

      expect(modele.erreur, 'Veuillez d’abord charger les favoris.');

      final favorisSauvegardes = await service.recupererFavoris();

      expect(favorisSauvegardes.length, 1);
      expect(favorisSauvegardes.first.nom, 'Orléans');
    });

    // Test 14
    test('Suppression interdite avant le chargement', () async {
      final service = FavorisService();

      await service.sauvegarderFavoris([orleans]);

      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.supprimerFavori(orleans);

      expect(modele.favorisCharges, false);

      expect(modele.erreur, 'Veuillez d’abord charger les favoris.');

      final favorisSauvegardes = await service.recupererFavoris();

      expect(favorisSauvegardes.length, 1);
      expect(favorisSauvegardes.first.nom, 'Orléans');
    });

    // Test 15
    test('Modification interdite apres un echec de chargement', () async {
      SharedPreferences.setMockInitialValues({
        'favoris': <String>['JSON invalide'],
      });

      final modele = FavorisModele();
      addTearDown(modele.dispose);

      await modele.chargerFavoris();

      expect(modele.favorisCharges, false);

      await modele.ajouterFavori(paris);
      await modele.supprimerFavori(orleans);

      expect(modele.favoris, isEmpty);

      expect(modele.erreur, 'Veuillez d’abord charger les favoris.');

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getStringList('favoris'), ['JSON invalide']);
    });

    // Test 16
    test('Modification autorisee apres un chargement reussi', () async {
      final modele = FavorisModele();
      addTearDown(modele.dispose);

      expect(modele.favorisCharges, false);

      await modele.chargerFavoris();

      expect(modele.favorisCharges, true);

      await modele.ajouterFavori(paris);

      expect(modele.favoris.length, 1);
      expect(modele.favoris.first.nom, 'Paris');
      expect(modele.erreur, isEmpty);
    });
  });
}
