import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../calculs/calcul_feu.dart';
import '../models/feu.dart';
import '../models/lieu.dart';
import '../models/lieu_actuel.dart';
import '../services/service_firms.dart';
import '../widgets/carte_feux.dart';

class EcranFeuxForet extends StatefulWidget {
  const EcranFeuxForet({super.key});

  @override
  State<EcranFeuxForet> createState() => _EcranFeuxForetState();
}

class _EcranFeuxForetState extends State<EcranFeuxForet> {
  final ServiceFirms _service = ServiceFirms();
  final TextEditingController _controleur = TextEditingController();

  List<Feu> _feux = [];
  bool _chargement = true;
  String? _erreur;
  int _nbJours = 7;
  Lieu? _lieuPrecedent;
  String _cle = '';
  bool _cleLue = false;

  @override
  void initState() {
    super.initState();
    _lireCle();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lieu = Provider.of<LieuActuel>(context).lieu; // récupération du lieu actuel
    if (lieu != _lieuPrecedent) {
      _lieuPrecedent = lieu;
      _charger(lieu);
    }
  }

  Future<void> _lireCle() async { // lecture de la cle dans les SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    _cle = prefs.getString('cle_firms') ?? '';
    _cleLue = true;
    if (!mounted) return;
    if (_lieuPrecedent != null) {
      _charger(_lieuPrecedent!);
    }
  }

  Future<void> _charger(Lieu lieu) async {
    if (!_cleLue) return;
    if (_cle.isEmpty) {
      setState(() => _chargement = false); // pas de cle, on ne charge pas
      return;
    }
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final debut = DateTime.now().subtract(Duration(days: _nbJours - 1));
      final feux = await _service.feux(lieu, 50, debut, _nbJours, _cle);
      if (!mounted) return;
      setState(() {
        _feux = feux;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Erreur lors du chargement des feux.';
        _chargement = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButton<int>(
          value: _nbJours,
          items: const [ // menu déroulant pour choisir le nombre de jours
            DropdownMenuItem(value: 1, child: Text('1 dernier jour')),
            DropdownMenuItem(value: 7, child: Text('7 derniers jours')),
            DropdownMenuItem(value: 15, child: Text('15 derniers jours')),
            DropdownMenuItem(value: 30, child: Text('30 derniers jours')),
          ],
          onChanged: (valeur) {
            if (valeur != null) { // mise à jour du nombre de jours et rechargement des feux
              setState(() => _nbJours = valeur);
              if (_lieuPrecedent != null) {
                _charger(_lieuPrecedent!);
              }
            }
          },
        ),
        Expanded(child: _contenu()),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('Source : NASA FIRMS (MODIS) - Carte : © OpenStreetMap')
        ),
      ],
    );
  }

  Widget _contenu() { // affichage du contenu selon l'état de chargement, d'erreur ou de données
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_cle.isEmpty) {
      return _formulaireCle();
    }
    if (_erreur != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_erreur!),
            ElevatedButton(
              onPressed: () {
                if (_lieuPrecedent != null) {
                  _charger(_lieuPrecedent!);
                }
              },
              child: const Text('Reessayer'),
            ),
          ],
        ),
      );
    }
    if (_feux.isEmpty) {
      return const Center(child: Text('Aucune detection sur cette periode.'));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nombre de detections : ${_feux.length}'),
              // garde ici tes deux Text (jour le plus actif, feu le plus intense)
            ],
          ),
        ),
        Expanded(
          child: CarteFeux(lieu: _lieuPrecedent!, feux: _feux),
        ),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
              'Attention : une detection satellite n\'est pas forcement un incendie.'),
        ),
      ],
    );
  }

  Widget _formulaireCle() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Entrez votre cle NASA FIRMS !'),
          TextField(
            controller: _controleur,
            decoration: const InputDecoration(labelText: 'Cle FIRMS'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('cle_firms', _controleur.text.trim());
              _cle = _controleur.text.trim();
              if (!mounted) return;
              _charger(_lieuPrecedent!);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}