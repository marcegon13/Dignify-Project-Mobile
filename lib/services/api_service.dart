import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dignify/core/api_config.dart';

class ApiService {
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<List<dynamic>> getTracks() async {
    try {
      print('DEBUG: Conectando a: ${ApiConfig.baseUrl}/recommended');
      final response = await _dio.get('${ApiConfig.baseUrl}/recommended');
      
      print('DEBUG: CUERPO RECIBIDO: ${response.data}');
      
      if (response.statusCode == 200) {
        dynamic rawData = response.data;
        List<dynamic> tracks = [];
        
        if (rawData is Map && rawData.containsKey('data')) {
          tracks = rawData['data'] is List ? rawData['data'] : [];
        } else if (rawData is List) {
          tracks = rawData;
        }

        if (tracks.isNotEmpty) {
          return tracks;
        }
      }
      
      print('DEBUG: Catálogo vacío o no encontrado en /recommended. Usando Mock Data.');
      return _generateMockTracks();

    } catch (e) {
      print('DEBUG: ERROR DE RED - Detalle: $e');
      return _generateMockTracks();
    }
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      print('DEBUG: Intento de Login para: $email');
      final response = await _dio.post(
        '${ApiConfig.baseUrl}/auth/login',
        data: {'email': email, 'password': password},
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = response.data['access_token'] ?? response.data['token'];
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('jwt_token', token);
          await prefs.setString('user_email', email);
          return response.data;
        }
      }
      return null;
    } catch (e) {
      print('DEBUG: Login Error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final token = await _getToken();
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('user_email');
      if (token == null || email == null) return null;

      final response = await _dio.get(
        '${ApiConfig.baseUrl}/users/profile/$email',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } catch (e) {
      return null;
    }
  }

  // MÉTODO RESTAURADO
  Future<bool> uploadTrack({
    required String filePath, 
    required String title, 
    required String genre,
  }) async {
    try {
      final token = await _getToken();
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('user_email');

      if (token == null || email == null) {
        print('DEBUG: No hay token o email para subir.');
        return false;
      }

      print('DEBUG: Subiendo archivo: $filePath');
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(filePath, filename: filePath.split('/').last),
        "title": title,
        "genre": genre,
        "userEmail": email,
      });

      final response = await _dio.post(
        '${ApiConfig.baseUrl}/tracks/upload',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
          sendTimeout: const Duration(seconds: 45),
        ),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("DEBUG: Upload Error: $e");
      return false;
    }
  }

  List<dynamic> _generateMockTracks() {
    return [
      {
        'id': 'mock-1',
        'title': 'Dignify ReFi Anthem',
        'artist': 'Liquid Ocean',
        'thumbnailUrl': 'https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?w=400',
        'sources': [{'provider': 'DIGNIFY'}]
      },
      {
        'id': 'mock-2',
        'title': 'Solar Energy Beats',
        'artist': 'Green Mind',
        'thumbnailUrl': 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=400',
        'sources': [{'provider': 'YOUTUBE'}]
      }
    ];
  }
}
