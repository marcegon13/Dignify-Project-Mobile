import 'package:flutter/material.dart';
import 'features/home/home_screen.dart';
import 'features/auth/login_screen.dart';
import 'services/api_service.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  bool _isLoggedIn = false;
  Map<String, dynamic>? _userProfile;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final profile = await _apiService.getProfile();
    if (profile != null) {
      if (mounted) {
        setState(() {
          _isLoggedIn = true;
          _userProfile = profile;
        });
      }
    }
  }

  void _onLoginSuccess() {
    _checkAuth();
    setState(() => _currentIndex = 0); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: _getScreen(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF050505),
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.transparent,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF007BFF), // Cobalt Web
          unselectedItemColor: Colors.white24,
          elevation: 0,
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          // Etiquetas reales de es.json web
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Inicio'),
            BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), label: 'Explorar'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Perfil'),
            BottomNavigationBarItem(icon: Icon(Icons.library_music_outlined), label: 'Biblioteca'),
          ],
        ),
      ),
    );
  }

  Widget _getScreen() {
    switch (_currentIndex) {
      case 0: return const HomeScreen();
      case 1: return const ExploreScreen();
      case 2: 
        return _isLoggedIn 
            ? ProfileScreen(profile: _userProfile!) 
            : LoginScreen(onLoginSuccess: _onLoginSuccess);
      case 3: return const LibraryScreen();
      default: return const HomeScreen();
    }
  }
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF050505),
      body: Center(child: Text('CATEGORÍAS DE EXPLORACIÓN', style: TextStyle(color: Colors.white24, letterSpacing: 1.5))),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final Map<String, dynamic> profile;
  const ProfileScreen({super.key, required this.profile});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 50, backgroundColor: Color(0xFF007BFF), child: Icon(Icons.person, size: 50)),
            const SizedBox(height: 24),
            Text(profile['name'] ?? 'Usuario', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(profile['email'] ?? '', style: const TextStyle(color: Colors.white30)),
            const SizedBox(height: 48),
            const Text('STATUS: ACTIVE', style: TextStyle(color: Color(0xFF007BFF), fontWeight: FontWeight.bold, letterSpacing: 2)),
          ],
        ),
      ),
    );
  }
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF050505),
      body: Center(child: Text('TU BIBLIOTECA REFI', style: TextStyle(color: Colors.white24, letterSpacing: 1.5))),
    );
  }
}
