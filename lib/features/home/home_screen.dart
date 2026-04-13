import 'package:flutter/material.dart';
import 'package:dignify/services/api_service.dart';
import 'package:dignify/features/home/widgets/track_card.dart';
import 'package:dignify/features/home/widgets/animated_logo.dart';
import 'package:dignify/features/studio/upload_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _tracks = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchTracks();
  }

  Future<void> _fetchTracks() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final results = await _apiService.getTracks();
      if (mounted) {
        setState(() {
          _tracks = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0F0F0F), Color(0xFF050505)],
              ),
            ),
          ),
          
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: Opacity(
                opacity: 0.05,
                child: Image.asset(
                  'assets/logo_static.png', 
                  width: MediaQuery.of(context).size.width * 0.9,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          RefreshIndicator(
            onRefresh: _fetchTracks,
            color: const Color(0xFF007BFF),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  backgroundColor: Colors.black.withOpacity(0.4),
                  elevation: 0,
                  toolbarHeight: 80,
                  centerTitle: false,
                  title: const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: AnimatedLogo(height: 42),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.cloud_upload_outlined, color: Colors.white60, size: 28),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadScreen())),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
                
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: _buildWebSearchBar(),
                  ),
                ),

                const SliverToBoxAdapter(
                   child: Padding(
                    padding: EdgeInsets.fromLTRB(24, 30, 24, 15),
                    child: Text(
                      'EL CATÁLOGO REFI',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                _isLoading 
                ? const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator(color: Color(0xFF007BFF))),
                  )
                : _tracks.isEmpty 
                  ? _buildEmptyState()
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 18,
                          crossAxisSpacing: 18,
                          childAspectRatio: 0.72,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => TrackCard(track: _tracks[index]),
                          childCount: _tracks.length,
                        ),
                      ),
                    ),
                
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebSearchBar() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: const InputDecoration(
          hintText: 'Música para surfear...',
          hintStyle: TextStyle(color: Colors.white24),
          prefixIcon: Icon(Icons.search, color: Colors.white30, size: 22),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_rounded, color: Colors.white10, size: 60),
            const SizedBox(height: 20),
            const Text(
              'EL CATÁLOGO ESTÁ VACÍO', 
              style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
            const SizedBox(height: 8),
            const Text(
              '¡Comenzá buscando la primera pista!',
              style: TextStyle(color: Colors.white12, fontSize: 12),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _fetchTracks,
              child: const Text('ACTUALIZAR', style: TextStyle(color: Color(0xFF007BFF))),
            )
          ],
        ),
      ),
    );
  }
}
