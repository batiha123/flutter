import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../widgets/management_drawer.dart';
import '../widgets/club_form_dialog.dart';
import '../models/club.dart';
import '../widgets/player_form_dialog.dart';
import 'home_page.dart';
import 'players_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Club>? clubs;
  int? players;
  bool failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == true) loadTotals();
  }

  Future<void> loadTotals() async {
    try {
      final savedClubs = await DatabaseHelper.instance.getClubs();
      final savedPlayers = await DatabaseHelper.instance.getJoueurs();
      if (!mounted) return;
      setState(() {
        clubs = savedClubs;
        players = savedPlayers.length;
        failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> addClub() async {
    final edited = await showClubFormDialog(context);
    if (edited == null) return;
    try {
      await DatabaseHelper.instance.insertClub(edited);
      await loadTotals();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not add this club. Check that its name is unique.')));
    }
  }

  Future<void> addPlayer() async {
    final available = clubs;
    if (available == null) return;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Ajoutez d’abord un club pour inscrire un joueur.")),
      );
      return;
    }
    final player = await showPlayerFormDialog(context,
        clubs: available, initialClubId: null);
    if (player == null) return;
    try {
      await DatabaseHelper.instance.insertJoueur(player);
      await loadTotals();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Impossible d’ajouter ce joueur.")),
        );
      }
    }
  }

  Widget section(String title, int? count, String photo, Widget page) {
    return Expanded(
        child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => page)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(photo,
                        height: 104,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true),
                    Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  failed || count == null
                                      ? '—'
                                      : count.toString(),
                                  style: const TextStyle(
                                      color: Color(0xFFBDEB89),
                                      fontSize: 32,
                                      height: 1,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 6),
                              Text(title,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                            ])),
                  ]),
            )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      drawer: const ManagementDrawer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              image: const DecorationImage(
                image: AssetImage('assets/images/stadium.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00101830), Color(0xE010152C)]),
              ),
              child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 144, 16, 24),
                  child: Text('Championship',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          height: 1.05,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w900))),
            ),
          ),
          const SizedBox(height: 28),
          const Text('Tableau de bord',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(children: [
            section('Clubs', clubs?.length, 'assets/images/clubs.jpg',
                const HomePage()),
            const SizedBox(width: 12),
            section('Joueurs', players, 'assets/images/players.jpg',
                const PlayersPage()),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
                child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFBDEB89),
                        foregroundColor: const Color(0xFF15210B),
                        minimumSize: const Size(0, 48)),
                    onPressed: addClub,
                    child: const Text('Ajouter un club'))),
            const SizedBox(width: 12),
            Expanded(
                child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFC1AEFF),
                        foregroundColor: const Color(0xFF241639),
                        disabledBackgroundColor: const Color(0xFF494159),
                        disabledForegroundColor: const Color(0xFFD5CDE0),
                        minimumSize: const Size(0, 48)),
                    onPressed: !failed && clubs != null ? addPlayer : null,
                    child: const Text('Ajouter un joueur'))),
          ]),
          if (failed)
            TextButton(
                onPressed: loadTotals,
                child: const Text('Totals unavailable · Retry')),
        ],
      ),
    );
  }
}
