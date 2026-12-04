import 'package:flutter_test/flutter_test.dart';

import 'package:climat_solaire/models/lieu.dart';
import 'package:climat_solaire/models/production_solaire_modele.dart';

void main() {
  final lieu = Lieu(nom: 'Orléans', latitude: 47.9028, longitude: 1.9093);

  group('Tests du modele de production solaire', () {
    test('Etat initial du modele', () {
      final modele = ProductionSolaireModele();

      expect(modele.lieu, isNull);
      expect(modele.productionAnnuelle, isNull);
      expect(modele.puissanceCrete, isNull);
      expect(modele.surface, isNull);
      expect(modele.ensoleillementAnnuel, isNull);

      modele.dispose();
    });

    test('Enregistrement des resultats solaires', () {
      final modele = ProductionSolaireModele();

      modele.enregistrerProduction(lieu, 3018.43, 3.0, 15.0, 1257.68);

      expect(modele.lieu, lieu);
      expect(modele.productionAnnuelle, 3018.43);
      expect(modele.puissanceCrete, 3.0);
      expect(modele.surface, 15.0);
      expect(modele.ensoleillementAnnuel, 1257.68);

      modele.dispose();
    });

    test('Reinitialisation des resultats', () {
      final modele = ProductionSolaireModele();

      modele.enregistrerProduction(lieu, 3018.43, 3.0, 15.0, 1257.68);

      modele.reinitialiser();

      expect(modele.lieu, isNull);
      expect(modele.productionAnnuelle, isNull);
      expect(modele.puissanceCrete, isNull);
      expect(modele.surface, isNull);
      expect(modele.ensoleillementAnnuel, isNull);

      modele.dispose();
    });

    test('Remplacement des anciens resultats', () {
      final modele = ProductionSolaireModele();

      modele.enregistrerProduction(lieu, 3018.43, 3.0, 15.0, 1257.68);

      modele.enregistrerProduction(lieu, 6036.87, 6.0, 30.0, 1257.68);

      expect(modele.productionAnnuelle, 6036.87);
      expect(modele.puissanceCrete, 6.0);
      expect(modele.surface, 30.0);

      modele.dispose();
    });

    test('Notification des changements', () {
      final modele = ProductionSolaireModele();

      int nombreNotifications = 0;

      modele.addListener(() {
        nombreNotifications++;
      });

      modele.enregistrerProduction(lieu, 3018.43, 3.0, 15.0, 1257.68);

      expect(nombreNotifications, 1);

      modele.reinitialiser();

      expect(nombreNotifications, 2);

      modele.dispose();
    });
  });
}
