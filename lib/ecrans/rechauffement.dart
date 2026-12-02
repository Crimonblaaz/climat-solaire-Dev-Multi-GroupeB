import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lieu_actuel.dart';
import '../models/lieu.dart';

class EcranRechauffement extends StatelessWidget {
  const EcranRechauffement({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Réchauffement'),
          Text(Provider.of<LieuActuel>(context).lieu.nom),
          ElevatedButton(
            onPressed: () {
              Provider.of<LieuActuel>(context, listen: false)
                  .changerLieu(Lieu(nom: 'Paris', latitude: 48.8566, longitude: 2.3522));
            },
            child: const Text('Changer le lieu'),
          ),
        ],
      ),
    );
  }
}