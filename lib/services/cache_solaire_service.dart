import 'package:shared_preferences/shared_preferences.dart';
import '../models/lieu.dart';

class CacheSolaireService {
  // Durée de validité du cache.
  static const int dureeValidite = 30;

  // Construire une clé différente pour chaque lieu.
  String _cle(Lieu lieu) {
    return 'solaire_${lieu.latitude}_${lieu.longitude}';
  }

  // Sauvegarder les données JSON et la date de récupération.
  Future<void> sauvegarder(Lieu lieu, String donnees) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_cle(lieu), donnees);

    await prefs.setString(
      '${_cle(lieu)}_date',
      DateTime.now().toIso8601String(),
    );
  }

  // Récupérer les données si elles sont encore valides.
  Future<String?> recuperer(Lieu lieu) async {
    final prefs = await SharedPreferences.getInstance();

    final donnees = prefs.getString(_cle(lieu));
    final date = prefs.getString('${_cle(lieu)}_date');

    if (donnees == null || date == null) {
      return null;
    }

    final dateSauvegarde = DateTime.tryParse(date);

    if (dateSauvegarde == null) {
      await supprimer(lieu);
      return null;
}
    final age = DateTime.now().difference(dateSauvegarde);

    if (age.inDays >= dureeValidite) {
      await supprimer(lieu);
      return null;
    }

    return donnees;
  }

  // Supprimer les données et leur date de sauvegarde.
  Future<void> supprimer(Lieu lieu) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_cle(lieu));
    await prefs.remove('${_cle(lieu)}_date');
  }
}