import 'package:flutter_test/flutter_test.dart';
import 'package:climat_solaire/calculs/calcul_solaire.dart';

void main() {
  group('Tests des calculs solaires', () {
    test('Calcul de l ensoleillement annuel', () {
      final resultat = calculerEnsoleillementAnnuel(3.4457);

      expect(resultat, closeTo(1257.6805, 0.001));
    });

    test('Calcul de la puissance crete pour 15 m2', () {
      final resultat = calculerPuissanceCrete(15);

      expect(resultat, closeTo(3.0, 0.001));
    });

    test('Calcul de la production annuelle pour Orleans', () {
      final resultat = calculerProductionAnnuelle(3.4457, 15);

      expect(resultat, closeTo(3018.4332, 0.001));
    });

    test('Calcul de la production pour 30 m2', () {
      final resultat = calculerProductionAnnuelle(3.4457, 30);

      expect(resultat, closeTo(6036.8664, 0.001));
    });

    test('Production avec une surface nulle', () {
      final resultat = calculerProductionAnnuelle(3.4457, 0);

      expect(resultat, 0);
    });

    test('Production sans ensoleillement', () {
      final resultat = calculerProductionAnnuelle(0, 15);

      expect(resultat, 0);
    });
  });
}
