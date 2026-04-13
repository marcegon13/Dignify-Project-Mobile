import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class AnimatedLogo extends StatefulWidget {
  final double height;
  const AnimatedLogo({super.key, this.height = 100});

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo> {
  VideoPlayerController? _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _controller = VideoPlayerController.asset('assets/logo_anim.mp4');
      
      // Añadimos una breve espera para evitar colisiones de MediaCodec en el arranque en frío
      await Future.delayed(const Duration(milliseconds: 200));
      
      await _controller!.initialize();
      await _controller!.setLooping(true);
      await _controller!.setVolume(0);
      
      if (mounted) {
        setState(() {});
        // Reproducir solo después del primer frame para evitar flickering/crashing en algunos dispositivos
        _controller!.play();
      }
    } catch (e) {
      debugPrint("Error loading animated logo: $e");
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError || _controller == null || !_controller!.value.isInitialized) {
      // Fallback: Logo de texto si el video falla
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: Text(
            'DIGNIFY',
            style: TextStyle(
              color: Color(0xFF00D1FF),
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 8,
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: widget.height,
      child: Center(
        child: AspectRatio(
          aspectRatio: _controller!.value.aspectRatio,
          child: VideoPlayer(_controller!),
        ),
      ),
    );
  }
}
