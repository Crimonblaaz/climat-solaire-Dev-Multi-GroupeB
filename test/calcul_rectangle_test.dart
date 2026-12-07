import 'package:flutter_test/flutter_test.dart';
import 'package:climat_solaire/calculs/calcul_rectangle.dart';

void main() {
  test('a l equateur, 111 km donnent 1 degre de chaque cote', () {
    expect(rectangleAutour(0, 0, 111), equals('-1.0,-1.0,1.0,1.0'));
  });

  test('a Orleans, le rectangle est plus large en longitude qu en latitude', () {
    final morceaux = rectangleAutour(47.9028, 1.9093, 20).split(',');
    final ouest = double.parse(morceaux[0]);
    final sud = double.parse(morceaux[1]);
    final est = double.parse(morceaux[2]);
    final nord = double.parse(morceaux[3]);

    expect(est - ouest, greaterThan(nord - sud));
  });
}