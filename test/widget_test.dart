import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_solaire/main.dart';
import 'package:climat_solaire/models/lieu_actuel.dart';
import 'package:climat_solaire/models/production_solaire_modele.dart';
import 'package:climat_solaire/models/favoris_modele.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Verification du demarrage de l application', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => LieuActuel(),

        child: ChangeNotifierProvider(
          create: (context) => ProductionSolaireModele(),

          child: ChangeNotifierProvider(
            create: (context) => FavorisModele(),

            child: const MonApp(),
          ),
        ),
      ),
    );

    await tester.pump();

    // Verifier la presence de la barre de navigation.
    expect(find.byType(NavigationBar), findsOneWidget);

    // Verifier la presence des quatre fonctionnalites.
    expect(find.text('Climat'), findsWidgets);
    expect(find.text('Solaire'), findsWidgets);
    expect(find.text('Rentabilité'), findsWidgets);
    expect(find.text('Feux'), findsWidgets);

    // Verifier la presence du bouton hamburger.
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });
}
