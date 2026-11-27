import 'package:flutter/material.dart';

import '../pages/home_page.dart';
import '../pages/players_page.dart';

class ManagementDrawer extends StatelessWidget {
  final int active;
  const ManagementDrawer({super.key, this.active = 0});

  @override
  Widget build(BuildContext context) {
    void open(Widget? page) {
      final navigator = Navigator.of(context);
      navigator.pop();
      navigator.popUntil((route) => route.isFirst);
      if (page != null) {
        navigator.push(MaterialPageRoute(builder: (_) => page));
      }
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage('assets/images/stadium.jpg'),
                    fit: BoxFit.cover,
                    colorFilter:
                        ColorFilter.mode(Color(0x880C1020), BlendMode.darken))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Championship',
                    style: TextStyle(color: Colors.white, fontSize: 22)),
              ],
            ),
          ),
          for (final (index, label, icon, page) in [
            (0, 'Accueil', Icons.dashboard_outlined, null),
            (1, 'Gestion des clubs', Icons.shield_outlined, const HomePage()),
            (
              2,
              'Gestion des joueurs',
              Icons.groups_outlined,
              const PlayersPage()
            ),
          ])
            ListTile(
                selected: active == index,
                selectedTileColor: const Color(0xFF303850),
                leading: Icon(icon),
                title: Text(label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(page)),
        ],
      ),
    );
  }
}
