import 'dart:math';

// Renvoie le rectangle "ouest,sud,est,nord" autour d'un point.
String rectangleAutour(double latitude, double longitude, double rayonKm) {
  final deltaLatitude = rayonKm / 111.0;
  final deltaLongitude = rayonKm / (111.0 * cos(latitude * pi / 180));
  // TROU : renvoyer le texte "ouest,sud,est,nord"
  return '${longitude - deltaLongitude},${latitude - deltaLatitude},${longitude + deltaLongitude},${latitude + deltaLatitude}';
}

