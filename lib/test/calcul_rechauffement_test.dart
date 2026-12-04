import 'package:flutter_test/flutter_test.dart';
import 'package:climat_solaire/calculs/calcul_rechauffement.dart';
import 'package:climat_solaire/models/temperature_annuelle.dart';


List<TemperatureAnnuelle> creerListe(
    int total, int nbPremieres, double tempDebut, double tempFin) {
  final liste = <TemperatureAnnuelle>[];
  for (var i = 0; i < total; i++) {
    liste.add(TemperatureAnnuelle(
      annee: 2000 + i,
      temperature: i < nbPremieres ? tempDebut : tempFin,
    ));
  }
  return liste;
}

void main() {
  group('moyenne', () {
    test('calcule la moyenne de plusieurs annees', () {
      final liste = [
        TemperatureAnnuelle(annee: 2000, temperature: 10.0),
        TemperatureAnnuelle(annee: 2001, temperature: 12.0),
      ];
      expect(moyenne(liste), closeTo(11.0, 0.001));
    });
  });

  group('ecartDixAnnees', () {
    test('ecart entre les 10 premieres et les 10 dernieres annees', () {
      // Arrange : 10 annees a 10.0, puis 10 annees a 11.5
      final liste = creerListe(20, 10, 10.0, 11.5);

      
      final ecart = ecartDixAnnees(liste);

      
      expect(ecart, closeTo(1.5, 0.001));
    });

    test('ecart nul si la temperature ne change pas', () {
      final liste = creerListe(30, 15, 11.0, 11.0);
      expect(ecartDixAnnees(liste), closeTo(0.0, 0.001));
    });

    test('ecart negatif si il fait plus froid a la fin', () {
      final liste = creerListe(20, 10, 12.0, 10.0);
      expect(ecartDixAnnees(liste), closeTo(-2.0, 0.001));
    });

    test('refuse une liste de moins de 20 annees', () {
      final liste = creerListe(5, 2, 10.0, 11.0);
      expect(() => ecartDixAnnees(liste), throwsArgumentError);
    });
  });
}