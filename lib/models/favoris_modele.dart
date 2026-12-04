import 'package:flutter/foundation.dart';

import 'lieu.dart';
import '../services/favoris_service.dart';

class FavorisModele with ChangeNotifier {
  final FavorisService _service = FavorisService();

  List<Lieu> _favoris = [];

  bool _chargement = false;
  bool _favorisCharges = false;
  String _erreur = '';

  // Getters.
  List<Lieu> get favoris => List.unmodifiable(_favoris);

  bool get chargement => _chargement;

  bool get favorisCharges => _favorisCharges;

  String get erreur => _erreur;

  // Charger les favoris sauvegardes.
  Future<void> chargerFavoris() async {
    if (_chargement) return;

    _chargement = true;
    _favorisCharges = false;
    _erreur = '';
    notifyListeners();

    try {
      _favoris = await _service.recupererFavoris();
      _favorisCharges = true;
    } catch (e) {
      _erreur = 'Impossible de récupérer les favoris.';
    }

    _chargement = false;
    notifyListeners();
  }

  // Verifier si un lieu est deja dans les favoris.
  bool estFavori(Lieu lieu) {
    for (final favori in _favoris) {
      if (favori.latitude == lieu.latitude &&
          favori.longitude == lieu.longitude) {
        return true;
      }
    }

    return false;
  }

  // Ajouter un lieu aux favoris.
  Future<void> ajouterFavori(Lieu lieu) async {
    if (_chargement) return;

    if (!_favorisCharges) {
      _erreur = 'Veuillez d’abord charger les favoris.';
      notifyListeners();
      return;
    }

    if (estFavori(lieu)) {
      _erreur = 'Ce lieu est déjà dans vos favoris.';
      notifyListeners();
      return;
    }

    _chargement = true;
    _erreur = '';
    notifyListeners();

    try {
      final nouveauxFavoris = List<Lieu>.from(_favoris);

      nouveauxFavoris.add(lieu);

      await _service.sauvegarderFavoris(nouveauxFavoris);

      _favoris = nouveauxFavoris;
    } catch (e) {
      _erreur = 'Impossible d’ajouter ce favori.';
    }

    _chargement = false;
    notifyListeners();
  }

  // Supprimer un lieu des favoris.
  Future<void> supprimerFavori(Lieu lieu) async {
    if (_chargement) return;

    if (!_favorisCharges) {
      _erreur = 'Veuillez d’abord charger les favoris.';
      notifyListeners();
      return;
    }

    _chargement = true;
    _erreur = '';
    notifyListeners();

    try {
      final nouveauxFavoris = List<Lieu>.from(_favoris);

      nouveauxFavoris.removeWhere(
        (favori) =>
            favori.latitude == lieu.latitude &&
            favori.longitude == lieu.longitude,
      );

      await _service.sauvegarderFavoris(nouveauxFavoris);

      _favoris = nouveauxFavoris;
    } catch (e) {
      _erreur = 'Impossible de supprimer ce favori.';
    }

    _chargement = false;
    notifyListeners();
  }
}
