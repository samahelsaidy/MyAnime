import 'package:go_router/go_router.dart';

import 'auth_service.dart';
import 'fav_page.dart';
import 'home_page.dart';
import 'login_page.dart';

// Home and Favourites are normal GoRoutes (no ShellRoute), as Part C requires.
final GoRouter router = GoRouter(
  initialLocation: '/home',
  redirect: (context, state) {
    final loggedIn = AuthService.isLoggedIn;
    final onLogin = state.matchedLocation == '/login';

    if (!loggedIn && !onLogin) return '/login'; // not logged in -> Login
    if (loggedIn && onLogin) return '/home'; // already logged in -> Home
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/fav', builder: (context, state) => const FavPage()),
  ],
);
