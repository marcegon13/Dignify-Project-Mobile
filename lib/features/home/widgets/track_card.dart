import 'package:flutter/material.dart';
import 'package:dignify/core/api_config.dart';

class TrackCard extends StatelessWidget {
  final dynamic track;
  const TrackCard({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    final title = track['title'] ?? 'Sin Título';
    final artist = track['artist'] ?? 'Artista Desconocido';
    final thumbnail = track['thumbnailUrl'] ?? '';
    final sources = track['sources'] as List? ?? [];
    final isDignify = sources.any((s) => s['provider'] == 'DIGNIFY');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _getImageUrl(thumbnail),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF151515),
                      child: const Icon(Icons.music_note, color: Colors.white10),
                    ),
                  ),
                  
                  // Botón de Play (Corrección de BoxShape.circle)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF007BFF).withOpacity(0.8),
                        shape: BoxShape.circle, // ERROR DE ENUM CORREGIDO
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
                    ),
                  ),

                  if (isDignify)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF007BFF).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.auto_awesome, size: 10, color: Colors.white),
                            SizedBox(width: 4),
                            Text('REFI', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getImageUrl(String? url) {
    if (url == null || url.isEmpty) return 'https://placehold.co/400.png';
    if (url.startsWith('http')) return url;
    
    // USANDO APICONFIG CON RUTA ABSOLUTA SEGURO
    final base = ApiConfig.baseUrl.replaceAll('/api', '');
    return '$base/uploads/avatars/$url';
  }
}
