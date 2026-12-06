import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lieu_actuel.dart';
import '../models/temperature_annuelle.dart';
import '../services/service_nasa_power.dart';
import '../calculs/calcul_rechauffement.dart';
import '../models/lieu.dart';

class EcranRechauffement extends StatefulWidget {
  const EcranRechauffement({super.key});

  @override
  State<EcranRechauffement> createState() => _EcranRechauffementState();
}

class _EcranRechauffementState extends State<EcranRechauffement> {
  List<TemperatureAnnuelle> _resultats = [];
  bool _chargement = true;
  String? _erreur;
  double? _ecart;
  Lieu? _lieuPrecedent;
  final ServiceNasaPower _service = ServiceNasaPower();

  @override
  void didChangeDependencies() { //méthode appelée lorsque les dépendances de l'état changent par exemple lorsque le lieu actuel change
    super.didChangeDependencies();
    final lieuActuel = Provider.of<LieuActuel>(context).lieu;
    if (_lieuPrecedent != lieuActuel) {
      _lieuPrecedent = lieuActuel;
      _chargerTemperatures(lieuActuel);
    }
  }

  Future<void> _chargerTemperatures(Lieu lieu) async{
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final liste = await _service.temperaturesAnnuelles(lieu);
      final ecart = ecartDixAnnees(liste);
      setState(() {
        _resultats = liste;
        _ecart = ecart;
        _chargement = false;

      });
      if (_service.depuisCache && mounted) { // mounted verifie que l'écran existe toujours avant d'afficher le SnackBar
        ScaffoldMessenger.of(context).showSnackBar( // SnackBar pour informer que les données proviennent du cache
          const SnackBar(
            content: Text('Donnees issues du cache'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch(e){
      setState(() {
        _erreur = 'Impossible de charger les donnees !';
        _chargement = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_erreur != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_erreur!),
            ElevatedButton(onPressed: () => _chargerTemperatures(_lieuPrecedent!), child: const Text('Reessayer')),
          ],
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'Depuis ${_resultats.first.annee}, la temperature moyenne a ${Provider.of<LieuActuel>(context).lieu.nom} '
            'a evolue de ${_ecart!.toStringAsFixed(1)} °C '
            '(ecart entre les 10 dernieres et les 10 premieres annees).',
          ),
        ),
        Expanded(child : GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 150,
      ),
      itemCount: _resultats.length,
      itemBuilder: (context, i) {
        return Card(
          child: Center(child: Text('${_resultats[i].annee}\n${_resultats[i].temperature.toStringAsFixed(1)} °C')), 
        );
        
      }, 
    )), const Padding(
          padding: EdgeInsets.all(8),
          child: Text('Source : NASA POWER'),)])
      ;
      
  }
}