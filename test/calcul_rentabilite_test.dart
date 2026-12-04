import 'package:flutter_test/flutter_test.dart';

import 'package:climat_solaire/calculs/calcul_rentabilite.dart';

void main() {
  group('Tests des calculs de rentabilite', () {
    test('Cout installation de 3 kWc', () {
      final resultat = calculerCoutInstallation(3.0);

      expect(resultat, 7500.0);
    });

    test('Cout installation de 6 kWc', () {
      final resultat = calculerCoutInstallation(6.0);

      expect(resultat, 15000.0);
    });

    test('Calcul energie autoconsommee', () {
      final resultat = calculerEnergieAutoconsommee(3000.0, 0.50);

      expect(resultat, 1500.0);
    });

    test('Calcul energie revendue', () {
      final resultat = calculerEnergieRevendue(3000.0, 0.50);

      expect(resultat, 1500.0);
    });

    test('Calcul economies annuelles', () {
      final resultat = calculerEconomiesAnnuelles(1500.0, 0.2001);

      expect(resultat, closeTo(300.15, 0.001));
    });

    test('Calcul revenus annuels', () {
      final resultat = calculerRevenusAnnuels(1500.0, 0.011);

      expect(resultat, closeTo(16.50, 0.001));
    });

    test('Calcul gain annuel', () {
      final resultat = calculerGainAnnuel(300.15, 16.50);

      expect(resultat, closeTo(316.65, 0.001));
    });

    test('Calcul temps de retour', () {
      final resultat = calculerTempsRetour(7500.0, 316.65);

      expect(resultat, closeTo(23.686, 0.001));
    });

    test('Gain annuel nul', () {
      final resultat = calculerTempsRetour(7500.0, 0.0);

      expect(resultat, isNull);
    });

    test('Gain annuel negatif', () {
      final resultat = calculerTempsRetour(7500.0, -100.0);

      expect(resultat, isNull);
    });

    test('Autoconsommation de 100 pour cent', () {
      final autoconsommee = calculerEnergieAutoconsommee(3000.0, 1.0);

      final revendue = calculerEnergieRevendue(3000.0, 1.0);

      expect(autoconsommee, 3000.0);
      expect(revendue, 0.0);
    });

    test('Autoconsommation de 0 pour cent', () {
      final autoconsommee = calculerEnergieAutoconsommee(3000.0, 0.0);

      final revendue = calculerEnergieRevendue(3000.0, 0.0);

      expect(autoconsommee, 0.0);
      expect(revendue, 3000.0);
    });
  });
}
