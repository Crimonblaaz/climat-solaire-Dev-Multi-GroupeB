import 'package:flutter/foundation.dart';

import 'lieu.dart';

class ProductionSolaireModele with ChangeNotifier {
  Lieu? _lieu;
  double? _productionAnnuelle;
  double? _puissanceCrete;
  double? _surface;
  double? _ensoleillementAnnuel;

  Lieu? get lieu => _lieu;
  double? get productionAnnuelle => _productionAnnuelle;
  double? get puissanceCrete => _puissanceCrete;
  double? get surface => _surface;
  double? get ensoleillementAnnuel => _ensoleillementAnnuel;

  void enregistrerProduction(
    Lieu lieu,
    double productionAnnuelle,
    double puissanceCrete,
    double surface,
    double ensoleillementAnnuel,
  ) {
    _lieu = lieu;
    _productionAnnuelle = productionAnnuelle;
    _puissanceCrete = puissanceCrete;
    _surface = surface;
    _ensoleillementAnnuel = ensoleillementAnnuel;

    notifyListeners();
  }

  void reinitialiser() {
    _lieu = null;
    _productionAnnuelle = null;
    _puissanceCrete = null;
    _surface = null;
    _ensoleillementAnnuel = null;

    notifyListeners();
  }
}
