import 'package:shared_preferences/shared_preferences.dart';
import '../models/lieu.dart';

class CacheTemperatureService {
  static const int dureeValidite = 30;

  // une cle differente pour chaque lieu
  String _cle(Lieu lieu) {
    return 'temperature_${lieu.latitude}_${lieu.longitude}';
  }

  Future<void> sauvegarder(Lieu lieu, String reponse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cle(lieu), reponse);
    await prefs.setString(
        '${_cle(lieu)}_date', DateTime.now().toIso8601String());
  }

  // renvoie la reponse sauvegardee ou null si absente ou trop ancienne
  Future<String?> recuperer(Lieu lieu) async {
    final prefs = await SharedPreferences.getInstance();
    final reponse = prefs.getString(_cle(lieu));
    final texteDate = prefs.getString('${_cle(lieu)}_date');

    if (reponse == null || texteDate == null) {
      return null;
    }

    final date = DateTime.tryParse(texteDate);
    final age = DateTime.now().difference(date!);
    if (age.inDays >= dureeValidite) {
      return null;
    }
    return reponse;
  }
}