import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models/cenote.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/gps_screen.dart';
import 'widgets/common_widgets.dart';

/// Widget raíz de EcoCenote. Mantiene el estado global de la app
/// (usuario autenticado con Firebase, cenotes, favoritos, pantalla activa)
/// y lo pasa hacia abajo a cada pantalla.
class EcoCenoteApp extends StatefulWidget {
  const EcoCenoteApp({super.key});

  @override
  State<EcoCenoteApp> createState() => _EcoCenoteAppState();
}

class _EcoCenoteAppState extends State<EcoCenoteApp> {
  String screen = 'login'; // login | home | explore | routes | profile | gps
  User? user;

  List<Cenote> cenotes = [];
  bool isLoading = true;
  String? error;

  List<Cenote> favorites = [];
  int visitedCount = 0;
  int ecoPointsFromServer = 0;
  Cenote? activeCenote;

  Future<void> _loadCenotes() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    final result = await ApiService.fetchCenotes();
    setState(() {
      cenotes = result.data;
      isLoading = false;
    });
  }

  Future<void> _loadFavorites() async {
    final ids = await ApiService.fetchFavoriteIds();
    if (ids == null) return; // sin conexión: se mantiene el estado local
    setState(() {
      favorites = cenotes.where((c) => ids.contains(c.id)).toList();
    });
  }

  Future<void> _loadProfile() async {
    final profile = await ApiService.fetchProfile();
    if (profile == null) return;
    setState(() {
      visitedCount = profile.visitedCount;
      ecoPointsFromServer = profile.ecoPoints;
    });
  }

  Future<void> _handleLogin(User firebaseUser) async {
    setState(() {
      user = firebaseUser;
      screen = 'home';
    });
    await ApiService.syncUser();
    await _loadCenotes();
    await _loadFavorites();
    await _loadProfile();
  }

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    setState(() {
      user = null;
      screen = 'login';
      cenotes = [];
      favorites = [];
      visitedCount = 0;
      ecoPointsFromServer = 0;
      activeCenote = null;
    });
  }

  // Prevención de duplicados + integración con la API de favoritos
  Future<void> _handleToggleFavorite(Cenote cenote) async {
    final exists = favorites.any((f) => f.id == cenote.id);
    if (exists) {
      setState(() => favorites.removeWhere((f) => f.id == cenote.id));
      await ApiService.deleteFavorite(cenote.id);
    } else {
      setState(() => favorites.add(cenote)); // ya validado que no existe
      await ApiService.saveFavorite(cenote);
    }
  }

  void _goToGPS(Cenote cenote) {
    setState(() {
      activeCenote = cenote;
      screen = 'gps';
    });
  }

  Future<void> _finishRoute() async {
    setState(() {
      activeCenote = null;
      screen = 'routes';
    });
    final profile = await ApiService.registerVisit();
    setState(() {
      if (profile != null) {
        visitedCount = profile.visitedCount;
        ecoPointsFromServer = profile.ecoPoints;
      } else {
        visitedCount += 1; // respaldo local si el backend no responde
      }
    });
  }

  int _navIndexFor(String s) => const ['home', 'explore', 'routes', 'profile'].indexOf(s);

  @override
  Widget build(BuildContext context) {
    if (screen == 'login' || user == null) {
      return Scaffold(
        body: LoginScreen(onLogin: _handleLogin),
      );
    }

    if (screen == 'gps') {
      return Scaffold(
        body: GPSScreen(cenote: activeCenote, onFinish: _finishRoute),
      );
    }

    final showNav = ['home', 'explore', 'routes', 'profile'].contains(screen);

    return Scaffold(
      appBar: screen == 'home'
          ? null
          : SectionTopBar(
              title: {
                'explore': 'Explorar cenotes',
                'routes': 'Mis rutas',
                'profile': 'Mi perfil',
              }[screen] ?? '',
            ),
      body: SafeArea(
        top: screen == 'home',
        bottom: false,
        child: _buildBody(),
      ),
      bottomNavigationBar: showNav
          ? BottomNavigationBar(
              currentIndex: _navIndexFor(screen),
              type: BottomNavigationBarType.fixed,
              selectedItemColor: const Color(0xFF0D9488),
              unselectedItemColor: const Color(0xFFD1D5DB),
              showUnselectedLabels: true,
              onTap: (index) {
                setState(() => screen = ['home', 'explore', 'routes', 'profile'][index]);
              },
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Inicio'),
                BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Explorar'),
                BottomNavigationBarItem(icon: Icon(Icons.map_outlined), activeIcon: Icon(Icons.map), label: 'Rutas'),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Perfil'),
              ],
            )
          : null,
    );
  }

  Widget _buildBody() {
    switch (screen) {
      case 'home':
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: HomeScreen(
              cenotes: cenotes,
              isLoading: isLoading,
              error: error,
              onRetry: _loadCenotes,
              favorites: favorites,
              onToggleFavorite: _handleToggleFavorite,
              goToGPS: _goToGPS,
            ),
          ),
        );
      case 'explore':
        return ExploreScreen(
          cenotes: cenotes,
          isLoading: isLoading,
          error: error,
          onRetry: _loadCenotes,
          favorites: favorites,
          onToggleFavorite: _handleToggleFavorite,
          onSelect: _goToGPS,
        );
      case 'routes':
        return RoutesScreen(
          favorites: favorites,
          onRemove: _handleToggleFavorite,
          goToGPS: _goToGPS,
        );
      case 'profile':
        return ProfileScreen(
          user: user?.isAnonymous == true ? 'Invitado' : (user?.email ?? ''),
          favoritesCount: favorites.length,
          visitedCount: visitedCount,
          ecoPointsOverride: ecoPointsFromServer,
          onLogout: _handleLogout,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
