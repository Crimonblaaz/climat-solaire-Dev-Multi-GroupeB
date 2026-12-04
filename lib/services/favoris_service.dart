import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/lieu.dart';

class FavorisService {
  static const String _cle = 'favoris';

  // Sauvegarder la liste des favoris.
  Future<void> sauvegarderFavoris(List<Lieu> favoris) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> donnees = [];

    for (final lieu in favoris) {
      final Map<String, dynamic> jsonLieu = {
        'nom': lieu.nom,
        'latitude': lieu.latitude,
        'longitude': lieu.longitude,
      };

      donnees.add(json.encode(jsonLieu));
    }

    final succes = await prefs.setStringList(_cle, donnees);

    if (!succes) {
      throw Exception('Impossible de sauvegarder les favoris.');
    }
  }

  // Recuperer la liste des favoris sauvegardes.
  Future<List<Lieu>> recupererFavoris() async {
    final prefs = await SharedPreferences.getInstance();

    final List<String>? donnees = prefs.getStringList(_cle);

    final List<Lieu> favoris = [];

    if (donnees == null) {
      return favoris;
    }

    for (final element in donnees) {
      final Map<String, dynamic> jsonLieu = json.decode(element);

      final lieu = Lieu(
        nom: jsonLieu['nom'],
        latitude: jsonLieu['latitude'].toDouble(),
        longitude: jsonLieu['longitude'].toDouble(),
      );

      favoris.add(lieu);
    }

    return favoris;
  }
}
