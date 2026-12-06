import 'package:flutter_test/flutter_test.dart';
import 'package:climat_solaire/services/lecture_firms.dart';

const entete =
    'latitude,longitude,brightness,scan,track,acq_date,acq_time,satellite,'
    'instrument,confidence,version,bright_t31,frp,daynight';
const ligne1 = '14.09829,-4.05439,301.75,1.03,1.02,2026-12-06,412,Aqua,MODIS,44,6.1NRT,289.65,5.29,N';

void main() {
  test('lit un feu dans un CSV', () {
    final feux = lireFeux('$entete\n$ligne1\n');
    expect(feux, hasLength(1));
    expect(feux[0].latitude, closeTo(14.09829, 0.00001));
    expect(feux[0].date, '2026-12-06');
    expect(feux[0].frp, closeTo(5.29, 0.01));
  });

  test('en-tete seul : aucun feu', () {
    expect(lireFeux('$entete\n'), isEmpty);
  });

  test('reponse vide : aucun feu', () {
    expect(lireFeux(''), isEmpty);
  });
}