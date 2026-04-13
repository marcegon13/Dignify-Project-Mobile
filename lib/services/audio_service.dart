import 'package:just_audio/just_audio.dart';

class AudioPlayerService {
  static final AudioPlayer player = AudioPlayer();
  
  static Future<void> playUrl(String url) async {
    try {
      print("AUDIOPLAYER: Intentando reproducir $url");
      await player.setUrl(url);
      player.play();
    } catch (e) {
      print("AUDIOPLAYER ERROR: $e");
    }
  }
}
