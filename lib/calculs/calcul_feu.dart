import '../models/feu.dart';

// Exemple : 3 feux dont 2 le meme jour -> {'2026-07-01': 2, '2026-07-02': 1}
Map<String, int> feuxParJour(List<Feu> feux) {
  final compte = <String, int>{};
  for (final feu in feux) {
    compte[feu.date] = (compte[feu.date] ?? 0) + 1;
  }
  return compte;
}

// Renvoie la date qui a le plus de feux, ou null si la liste est vide
String? jourLePlusActif(List<Feu> feux) {
  if (feux.isEmpty) return null;
  final compte = feuxParJour(feux);
  String? meilleur;
  var max = 0;
  for (final entree in compte.entries) {
    if (entree.value > max) {
      meilleur = entree.key;
      max = entree.value;
    }
  }
  return meilleur;
}

// Renvoie le feu avec le plus grand frp, ou null si la liste est vide
Feu? feuLePlusIntense(List<Feu> feux) {
  if (feux.isEmpty) return null;
  var meilleur = feux.first;
  for (final feu in feux) {
    if (feu.frp > meilleur.frp) {
      meilleur = feu;
    }
  }
  return meilleur;
}