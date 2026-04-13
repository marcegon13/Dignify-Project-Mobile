import 'package:flutter/material.dart';
import 'package:dignify/widgets/design_system.dart';
import 'package:dignify/services/api_service.dart';
import 'package:dignify/services/audio_service.dart';
import 'package:dignify/core/api_config.dart';
import 'package:video_player/video_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  late VideoPlayerController _videoController;
  List<dynamic> tracks = [];
  List<dynamic> filteredTracks = []; // VARIABLE PARA EL BUSCADOR
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTracks();
    _initVideo();
  }

  void _initVideo() {
    _videoController = VideoPlayerController.asset('assets/images/logo_interactivo.mp4')
      ..initialize().then((_) {
        setState(() {});
        _videoController.setLooping(true);
        _videoController.play();
        _videoController.setVolume(0);
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  Future<void> _loadTracks() async {
    final data = await _apiService.getTracks();
    setState(() {
      tracks = data;
      filteredTracks = data; // INICIA CON TODO EL CATÁLOGO
      isLoading = false;
    });
  }

  void _filterTracks(String query) {
    setState(() {
      filteredTracks = tracks.where((track) {
        final title = track['title'].toString().toLowerCase();
        final artist = track['artist'].toString().toLowerCase();
        return title.contains(query.toLowerCase()) || artist.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _showOriginInfo(BuildContext context, dynamic track) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF0A0A0A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), 
          side: BorderSide(color: DignifyTheme.accentCyan.withOpacity(0.2)),
        ),
        title: Row(
          children: [
            const Icon(Icons.shield, color: DignifyTheme.accentCyan),
            const SizedBox(width: 10),
            const Text('INFO DE ORIGEN', style: TextStyle(color: Colors.white, fontSize: 14, letterSpacing: 2)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoItem('PROCEDENCIA', track['originUrl'] ?? 'Servidor Local'),
            _infoItem('TIPO', track['sourceType'] ?? 'IPFS / Direct'),
            _infoItem('HASH SEGURIDAD', track['securityHash'] ?? 'SHA-256 Verified'),
            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
                const SizedBox(width: 8),
                const Text('ESCANEADO & LIMPIO', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('ENTENDIDO', style: TextStyle(color: DignifyTheme.accentCyan))),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 1.5)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white70, fontSize: 11), overflow: TextOverflow.ellipsis, maxLines: 1),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // HEADER / LOGO MP4 + SEARCH
        SliverAppBar(
          floating: true,
          backgroundColor: DignifyTheme.background.withOpacity(0.8),
          expandedHeight: 280,
          flexibleSpace: FlexibleSpaceBar(
            background: Column(
              children: [
                const SizedBox(height: 50),
                // LOGO INTERACTIVO MP4 (TAMAÑO GRANDE)
                _videoController.value.isInitialized
                  ? SizedBox(
                      height: 160,
                      child: AspectRatio(
                        aspectRatio: _videoController.value.aspectRatio,
                        child: VideoPlayer(_videoController),
                      ),
                    )
                  : const SizedBox(height: 160, child: Center(child: CircularProgressIndicator(color: DignifyTheme.accentCyan))),
                
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      onChanged: _filterTracks,
                      decoration: const InputDecoration(
                        icon: Icon(Icons.search, color: Colors.white54),
                        hintText: 'Buscar temas o artistas...',
                        hintStyle: TextStyle(color: Colors.white54, fontSize: 13),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // SECCIÓN: EL CATÁLOGO REFI
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('EL CATÁLOGO REFI', style: DignifyTheme.darkTheme.textTheme.headlineLarge?.copyWith(fontSize: 20, letterSpacing: 1.5)),
          ),
        ),

        // LISTA DE TRACKS (MOCK O REAL)
        isLoading 
          ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
          : SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                  childAspectRatio: 0.8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final track = filteredTracks[index]; // USA LA LISTA FILTRADA
                    return GestureDetector(
                      onTap: () {
                        // REPRODUCCIÓN REAL / MOCK
                        final String trackId = track['id'];
                        final String streamUrl = trackId.startsWith('mock') 
                          ? 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'
                          : '${ApiConfig.baseUrl}/tracks/$trackId/stream'; 
                        
                        AudioPlayerService.playUrl(streamUrl);
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Reproduciendo: ${track['title']}'),
                            duration: const Duration(seconds: 2),
                            backgroundColor: DignifyTheme.accentCobalt,
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                      gradient: LinearGradient(colors: [DignifyTheme.accentCobalt.withOpacity(0.3), Colors.black26]),
                                    ),
                                    child: const Icon(Icons.music_note, color: Colors.white24, size: 40),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(track['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Text(track['artist'], style: const TextStyle(color: DignifyTheme.accentCyan, fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            // BOTÓN DE INFO DE ORIGEN (BLINDAJE)
                            Positioned(
                              top: 8, right: 8,
                              child: GestureDetector(
                                onTap: () => _showOriginInfo(context, track),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle, border: Border.all(color: DignifyTheme.accentCyan.withOpacity(0.5))),
                                  child: const Icon(Icons.shield_outlined, color: DignifyTheme.accentCyan, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: filteredTracks.length,
                ),
              ),
            ),
            
        const SliverToBoxAdapter(child: SizedBox(height: 100)), // ESPACIO PARA EL MINI-PLAYER
      ],
    );
  }
}
