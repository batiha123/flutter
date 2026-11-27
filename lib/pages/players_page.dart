import '../widgets/directory_banner.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/database_helper.dart';
import '../models/club.dart';
import '../models/joueur.dart';
import '../widgets/management_drawer.dart';
import '../widgets/player_form_dialog.dart';

class PlayersPage extends StatefulWidget {
  final Club? club;

  const PlayersPage({super.key, this.club});

  @override
  State<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends State<PlayersPage> {
  List<Joueur> _players = [];
  List<Club> _clubs = [];
  int? filterClub;
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final result = await Future.wait([
      DatabaseHelper.instance.getJoueurs(clubId: widget.club?.id),
      DatabaseHelper.instance.getClubs(),
    ]);
    if (!mounted) return;
    setState(() {
      _players = result[0] as List<Joueur>;
      _clubs = result[1] as List<Club>;
      _loading = false;
    });
  }

  List<Joueur> get _visiblePlayers {
    final term = _search.trim().toLowerCase();

    return _players.where((player) {
      if (filterClub != null && player.clubId != filterClub) return false;
      final clubName = _clubName(player.clubId).toLowerCase();
      return player.nom.toLowerCase().contains(term) ||
          player.prenom.toLowerCase().contains(term) ||
          player.telephone.toLowerCase().contains(term) ||
          clubName.contains(term);
    }).toList();
  }

  String _clubName(int id) {
    for (final club in _clubs) {
      if (club.id == id) return club.libelle;
    }
    return 'Unknown club';
  }

  Future<void> _addPlayer() async {
    if (_clubs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a club before adding players.')),
      );
      return;
    }
    final player = await showPlayerFormDialog(context,
        clubs: _clubs, initialClubId: widget.club?.id);
    if (player == null) return;
    await DatabaseHelper.instance.insertJoueur(player);
    await _loadData();
  }

  Future<void> _editPlayer(Joueur player) async {
    final updated = await showPlayerFormDialog(
      context,
      clubs: _clubs,
      initialClubId: player.clubId,
      joueur: player,
    );
    if (updated == null) return;
    await DatabaseHelper.instance.updateJoueur(updated);
    await _loadData();
  }

  Future<void> _deletePlayer(Joueur player) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete player?'),
        content: Text('Delete ${player.prenom} ${player.nom}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton.tonal(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true || player.id == null) return;
    await DatabaseHelper.instance.deleteJoueur(player.id!);
    await _loadData();
  }

  Future<void> _callPlayer(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (!await launchUrl(uri) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Calling is not available on this device.')),
      );
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    final compact = phone.trim().replaceAll(RegExp(r'[\s().-]'), '');
    final digits = compact.replaceFirst(RegExp(r'^(\+|00)'), '');
    if (!(compact.startsWith('+') || compact.startsWith('00')) ||
        !RegExp(r'^[1-9][0-9]{6,14}$').hasMatch(digits)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Modifiez le numéro avec son indicatif international (+ suivi du code pays) pour ouvrir WhatsApp.')));
      return;
    }
    try {
      if (await launchUrl(Uri.https('wa.me', '/$digits'),
          mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Some devices have no application for external links.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir WhatsApp.')));
    }
  }

  Future<void> openProfile(Joueur initial) async {
    var player = initial;
    await Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => StatefulBuilder(builder: (ctx, refresh) {
                  Future<void> apply(Future<void> Function() action) async {
                    await action();
                    if (!ctx.mounted) return;
                    final matches = _players.where((p) => p.id == player.id);
                    if (matches.isEmpty) {
                      Navigator.pop(ctx);
                    } else {
                      refresh(() => player = matches.first);
                    }
                  }

                  final club = _clubName(player.clubId);
                  return Scaffold(
                    appBar:
                        AppBar(title: const Text('Profil du joueur'), actions: [
                      IconButton(
                          tooltip: 'Modifier',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => apply(() => _editPlayer(player))),
                      IconButton(
                          tooltip: 'Supprimer',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => apply(() => _deletePlayer(player))),
                    ]),
                    body:
                        ListView(padding: const EdgeInsets.all(16), children: [
                      Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(colors: [
                                Color(0xFF233959),
                                Color(0xFF443477)
                              ])),
                          child: Column(children: [
                            _PlayerAvatar(player: player, radius: 48),
                            const SizedBox(height: 14),
                            Text('${player.prenom} ${player.nom}',
                                textAlign: TextAlign.center,
                                style: Theme.of(ctx).textTheme.headlineSmall),
                            Text(club),
                          ])),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                          onPressed: () => _callPlayer(player.telephone),
                          icon: const Icon(Icons.call),
                          label: Text('Appeler · ${player.telephone}')),
                      OutlinedButton.icon(
                        onPressed: () => _openWhatsApp(player.telephone),
                        icon: const Icon(Icons.chat_outlined),
                        label: const Text('Écrire sur WhatsApp'),
                      ),
                      Card(
                          child: Column(children: [
                        ListTile(
                            leading: const Icon(Icons.cake_outlined),
                            title: const Text('Âge'),
                            subtitle: Text(player.age == null
                                ? '—'
                                : '${player.age} ans')),
                        ListTile(
                            leading: const Icon(Icons.calendar_today_outlined),
                            title: const Text('Date de naissance'),
                            subtitle: Text(player.dateNaiss)),
                        ListTile(
                            leading: const Icon(Icons.shield_outlined),
                            title: const Text('Club associé'),
                            subtitle: Text(club)),
                      ])),
                    ]),
                  );
                })));
  }

  @override
  Widget build(BuildContext context) {
    final shown = _visiblePlayers;
    final title = widget.club?.libelle ?? 'Gestion des joueurs';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      drawer: widget.club == null ? const ManagementDrawer(active: 2) : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _search = value),
              decoration: const InputDecoration(
                hintText: 'Rechercher un joueur, un club, un numéro',
                prefixIcon: Icon(Icons.search),
                filled: true,
              ),
            ),
          ),
          if (widget.club == null && _clubs.isNotEmpty)
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  ChoiceChip(
                      label: const Text('Tous'),
                      selected: filterClub == null,
                      onSelected: (_) => setState(() => filterClub = null)),
                  for (final club in _clubs)
                    Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                            label: Text(club.libelle),
                            selected: filterClub == club.id,
                            onSelected: (on) => setState(
                                () => filterClub = on ? club.id : null))),
                ])),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : shown.isEmpty
                    ? Center(
                        child: const Text('Aucun joueur trouvé'),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: shown.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0)
                              return DirectoryBanner(
                                  title: widget.club?.libelle ?? 'Joueurs',
                                  count: shown.length,
                                  photo: 'players');
                            final player = shown[index - 1];
                            return Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: _PlayerAvatar(player: player),
                                title: Text('${player.prenom} ${player.nom}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                    '${_clubName(player.clubId)}\n${player.age == null ? '' : '${player.age} ans'}'),
                                onTap: () => openProfile(player),
                                trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                          tooltip: 'Appeler',
                                          icon: const Icon(Icons.call_outlined,
                                              color: Color(0xFFBDEB89)),
                                          onPressed: () =>
                                              _callPlayer(player.telephone)),
                                      IconButton(
                                          tooltip: 'WhatsApp',
                                          icon: const Icon(Icons.chat_outlined),
                                          onPressed: () =>
                                              _openWhatsApp(player.telephone)),
                                    ]),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPlayer,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nouveau joueur'),
      ),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  final Joueur player;
  final double radius;
  const _PlayerAvatar({required this.player, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final path = player.photo;
    if (path != null && path.isNotEmpty) {
      return CircleAvatar(
          radius: radius, backgroundImage: Image.file(File(path)).image);
    }
    return CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFF393353),
        child: Text(
            (player.prenom.characters.take(1).toString() +
                    player.nom.characters.take(1).toString())
                .toUpperCase(),
            style: const TextStyle(
                color: Color(0xFFDBCEFF), fontWeight: FontWeight.bold)));
  }
}
