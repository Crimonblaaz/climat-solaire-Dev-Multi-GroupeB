import 'package:flutter_test/flutter_test.dart';
import 'package:climat_solaire/models/feu.dart';
import 'package:climat_solaire/calculs/calcul_feu.dart';

void main() {
  final feux = [
    Feu(latitude: 47.9, longitude: 1.9, date: '2026-07-01', frp: 10.0),
    Feu(latitude: 47.8, longitude: 1.8, date: '2026-07-01', frp: 50.0),
    Feu(latitude: 47.7, longitude: 1.7, date: '2026-07-02', frp: 20.0),
  ];

  group('calcul feux', () {
    test('feuxParJour compte les feux de chaque date', () {
      expect(feuxParJour(feux), {'2026-07-01': 2, '2026-07-02': 1});
    });

    test('jourLePlusActif donne la date avec le plus de feux', () {
      expect(jourLePlusActif(feux), '2026-07-01');
    });

    test('feuLePlusIntense donne le feu avec le plus grand frp', () {
      expect(feuLePlusIntense(feux)!.frp, 50.0);
    });

    test('liste vide -> null', () {
      expect(jourLePlusActif([]), isNull);
      expect(feuLePlusIntense([]), isNull);
    });
  });
}