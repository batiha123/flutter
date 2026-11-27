import '../widgets/directory_banner.dart';
import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/club.dart';
import '../widgets/club_form_dialog.dart';
import '../widgets/management_drawer.dart';
import 'players_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Club> _clubs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadClubs();
  }

  Future<void> _loadClubs() async {
    final clubs = await DatabaseHelper.instance.getClubs();
    if (!mounted) return;
    setState(() {
      _clubs = clubs;
      _loading = false;
    });
  }

  Future<void> _addClub() async {
    final edited = await showClubFormDialog(context);
    if (edited == null) return;
    try {
      await DatabaseHelper.instance.insertClub(edited);
      await _loadClubs();
    } catch (_) {
      if (mounted) _showMessage('A club with that name may already exist.');
    }
  }

  Future<void> _editClub(Club club) async {
    final edited = await showClubFormDialog(context, club: club);
    if (edited == null || club.id == null) return;
    try {
      await DatabaseHelper.instance.updateClub(club.id!, edited);
      await _loadClubs();
    } catch (_) {
      if (mounted) _showMessage('A club with that name may already exist.');
    }
  }

  Future<void> _deleteClub(Club club) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete club?'),
        content: Text('Delete ${club.libelle} and all its players?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || club.id == null) return;
    await DatabaseHelper.instance.deleteClub(club.id!);
    await _loadClubs();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clubs')),
      drawer: const ManagementDrawer(active: 1),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _clubs.isEmpty
              ? _EmptyState(
                  icon: Icons.shield_outlined,
                  title: 'No clubs yet',
                  message: 'Add the first club to build your league.',
                  actionLabel: 'Add club',
                  onAction: _addClub,
                )
              : RefreshIndicator(
                  onRefresh: _loadClubs,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    children: [
                      DirectoryBanner(title: 'Clubs', count: _clubs.length, photo: 'clubs'),
                      const SizedBox(height: 12),
                      for (final club in _clubs)
                        Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(radius: 25, foregroundImage: club.badge == null ? null : MemoryImage(club.badge!), backgroundColor: const Color(0xFF2B3953), child: Text(club.libelle.trim().characters.take(2).toString().toUpperCase(), style: const TextStyle(color: Color(0xFFADE3FF), fontWeight: FontWeight.bold))),
                            title: Text(club.libelle, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: const Text('View squad'),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlayersPage(club: club),
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') _editClub(club);
                                if (value == 'delete') _deleteClub(club);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addClub,
        icon: const Icon(Icons.add),
        label: const Text('Add club'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: onAction, icon: const Icon(Icons.add), label: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
