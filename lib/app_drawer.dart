import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth_service.dart';

/// PART C: change this to `false` to run TEST 2 (push / pop).
/// `true`  -> TEST 1 (context.go)
const bool kNavigateWithGo = true;

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.currentRoute, this.onReturn});

  final String currentRoute;

  /// Called when we come back from a pushed page (used by the Test 2 fix).
  final VoidCallback? onReturn;

  Future<void> _goHome(BuildContext context) async {
    final router = GoRouter.of(context);
    Navigator.of(context).pop(); // close the drawer
    if (currentRoute != '/home') router.go('/home');
  }

  Future<void> _openFavourites(BuildContext context) async {
    final router = GoRouter.of(context);
    Navigator.of(context).pop(); // close the drawer
    if (currentRoute == '/fav') return;

    if (kNavigateWithGo) {
      router.go('/fav'); // TEST 1
    } else {
      await router.push('/fav'); // TEST 2
      onReturn?.call();
    }
  }

  Future<void> _logout(BuildContext context) async {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    await AuthService.logout();
    router.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration:
                BoxDecoration(color: Theme.of(context).colorScheme.primary),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('MyAnime',
                      style: TextStyle(color: Colors.white, fontSize: 24)),
                  Text(AuthService.currentUser ?? '',
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            selected: currentRoute == '/home',
            onTap: () => _goHome(context),
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Favourites'),
            selected: currentRoute == '/fav',
            onTap: () => _openFavourites(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log out'),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
