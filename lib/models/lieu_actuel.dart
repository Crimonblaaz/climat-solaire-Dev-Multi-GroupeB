import 'package:flutter/widgets.dart';
import 'lieu.dart';

class LieuActuel with ChangeNotifier{
  Lieu _lieu = Lieu(nom: 'Orléans', latitude: 47.9028, longitude: 1.9093);
  Lieu get lieu => _lieu;

  void changerLieu(Lieu nouveau) {
    _lieu = nouveau;
    notifyListeners();
  }
}
