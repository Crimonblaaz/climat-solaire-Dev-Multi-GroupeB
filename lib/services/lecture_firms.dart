import '../models/feu.dart';

List<Feu> lireFeux(String csv) {
  final lignes = csv.split('\n');

  // Une reponse vide ou avec l'en-tete seul = aucun feu.
  if (lignes.length < 2) {
    return [];
  }

  // La premiere ligne donne les noms des colonnes.
  final entete = lignes[0].trim().split(',');
  final posLat = entete.indexOf('latitude'); 
  final posLon = entete.indexOf('longitude');
  final posDate = entete.indexOf('acq_date');
  final posFRP = entete.indexOf('frp');

  final feux = <Feu>[];
  for (var i = 1; i < lignes.length; i++) {
    final ligne = lignes[i].trim();
    if (ligne.isEmpty) {
      continue; // on saute les lignes vides
    }
    final colonnes = ligne.split(',');
    feux.add(Feu(
      latitude: double.parse(colonnes[posLat]),
      longitude: double.parse(colonnes[posLon]),
      date: colonnes[posDate],
      frp: double.parse(colonnes[posFRP]),
    ));
  }
  return feux;
}