import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:dignify/widgets/design_system.dart';
import 'package:dignify/view/home_screen.dart';
import 'package:dignify/view/profile_screen.dart';
import 'package:dignify/view/upload_screen.dart';
import 'package:dignify/view/artist_upload_screen.dart';
import 'package:dignify/view/login_screen.dart';
import 'package:dignify/services/audio_service.dart';
import 'dart:ui';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  bool isLoggedIn = true; // Simulación de sesión activa

  // ORDEN DE LA WEB: Home, Explore, Library, Profile
  final List<Widget> _screens = [
    const HomeScreen(),
    const _ExploreScreen(), // CATEGORÍAS REALES
    const _LibraryTabs(),
    const ProfileScreen(),
  ];

  void _handleLogout() {
    setState(() {
      isLoggedIn = false;
    });
    // Navegación real al login al cerrar sesión
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundBrand(child: IndexedStack(index: _currentIndex, children: _screens)),
      extendBody: true,
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: DignifyTheme.accentCyan,
              unselectedItemColor: Colors.white30,
              showUnselectedLabels: true,
              selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              unselectedLabelStyle: const TextStyle(fontSize: 10),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
                BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
                BottomNavigationBarItem(icon: Icon(Icons.library_music), label: 'Library'),
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryTabs extends StatelessWidget {
  const _LibraryTabs();
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            const Text('YOUR LIBRARY', style: TextStyle(letterSpacing: 4, fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white38)),
            const SizedBox(height: 25),
            
            // ACCIONES PRINCIPALES (BOTONES DE SUBIDA)
            _buildUploadButton(
              context, 
              'DIGNIFY FOR ARTISTS', 
              'Lanzar música oficial (WAV/MP3)', 
              Icons.star_rounded,
              DignifyTheme.accentCobalt,
              const ArtistUploadScreen()
            ),
            const SizedBox(height: 12),
            _buildUploadButton(
              context, 
              'ESTUDIO REFI', 
              'Subir favoritos y descubrimientos', 
              Icons.auto_awesome,
              Colors.white.withOpacity(0.05),
              const UploadScreen(),
              textColor: Colors.white70
            ),
            
            const SizedBox(height: 30),
            
            // PESTAÑAS DE CONTENIDO (ABAJO)
            const TabBar(
              indicatorColor: DignifyTheme.accentCyan,
              labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
              unselectedLabelColor: Colors.white24,
              tabs: [Tab(text: 'FAVORITOS'), Tab(text: 'LANZAMIENTOS')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildListPlaceholder('No tienes favoritos guardados'),
                  _buildReleasesList(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListPlaceholder(String text) {
    return Center(child: Text(text, style: const TextStyle(color: Colors.white24, fontSize: 12)));
  }

  Widget _buildReleasesList(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 20),
      children: [
        _buildTrackItem('Apertura', 'marcegon13'),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildTrackItem(String title, String artist) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(width: 45, height: 45, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), gradient: const LinearGradient(colors: [DignifyTheme.accentCobalt, Colors.black])), child: const Icon(Icons.music_note, color: Colors.white, size: 20)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(artist, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      trailing: IconButton(icon: const Icon(Icons.play_circle_fill, color: DignifyTheme.accentCyan, size: 28), onPressed: () => AudioPlayerService.playUrl('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3')),
    );
  }

  Widget _buildUploadButton(BuildContext context, String title, String sub, IconData icon, Color color, Widget target, {Color textColor = Colors.white}) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => target)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 13)),
                Text(sub, style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 9)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
          ],
        ),
      ),
    );
  }
}

class MiniPlayer extends StatefulWidget {
  const MiniPlayer({super.key});
  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: AudioPlayerService.player.playerStateStream,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data?.playing ?? false;
        if (snapshot.data?.processingState == ProcessingState.idle) return const SizedBox.shrink();
        return ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 70,
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.1))),
              child: Row(
                children: [
                  const Icon(Icons.music_note, color: DignifyTheme.accentCyan),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Reproduciendo...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                  IconButton(icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow), onPressed: () => isPlaying ? AudioPlayerService.player.pause() : AudioPlayerService.player.play()),
                ],
              ),
            ),
          ),
        );
      }
    );
  }
}

class _ExploreScreen extends StatelessWidget {
  const _ExploreScreen();

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'title': 'FOCUS / CODING', 'mood': 'Glacial Syntax & Ambient', 'icon': Icons.code},
      {'title': 'SURF VIBES', 'mood': 'Relaxed Coastal Beats', 'icon': Icons.waves},
      {'title': 'INDEPENDENT REFI', 'mood': 'Social Impact Sounds', 'icon': Icons.public},
      {'title': 'HIDDEN GEMS', 'mood': 'Undiscovered Talent', 'icon': Icons.diamond},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('EXPLORE MOODS', style: TextStyle(letterSpacing: 4, fontSize: 10, fontWeight: FontWeight.bold, color: DignifyTheme.accentCyan)),
          const SizedBox(height: 15),
          const Text('¿QUÉ QUIERES SENTIR?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 30),
          ...categories.map((cat) => _buildMoodCard(cat)).toList(),
        ],
      ),
    );
  }

  Widget _buildMoodCard(Map<String, dynamic> cat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(colors: [Colors.white.withOpacity(0.05), Colors.transparent]),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Icon(cat['icon'] as IconData, color: DignifyTheme.accentCyan, size: 30),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cat['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(cat['mood'] as String, style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.white24),
        ],
      ),
    );
  }
}
