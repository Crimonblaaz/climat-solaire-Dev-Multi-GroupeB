import '../models/temperature_annuelle.dart';


double moyenne(List<TemperatureAnnuelle> temperatures) {
  double somme = 0.0;
  for (final t in temperatures) {
    somme += t.temperature;
  }
  return somme / temperatures.length;
}

double ecartDixAnnees(List<TemperatureAnnuelle> temperatures) { //calcule l'ecart de température entre les 10 premières années et les 10 dernières années
  if (temperatures.length < 20) {
    throw ArgumentError('Il faut au moins 20 ans de données pour calculer l\'écart sur 10 ans.');
  }
  
  final double moyennePremieresDixAnnees = moyenne(temperatures.sublist(0, 10)); //on calcule la moyenne des 10 premières années
  final double moyenneDernieresDixAnnees = moyenne(temperatures.sublist(temperatures.length - 10)); //on calcule la moyenne des 10 dernières années
  return moyenneDernieresDixAnnees - moyennePremieresDixAnnees;
}