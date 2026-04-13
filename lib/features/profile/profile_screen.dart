import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  final List<String> _odsOptions = [
    'Fin de la Pobreza', 'Hambre Cero', 'Salud y Bienestar', 'Educación de Calidad',
    'Igualdad de Género', 'Agua Limpia', 'Energía Asequible', 'Trabajo Decente',
    'Industria e Innovación', 'Reducción de Desigualdades', 'Ciudades Sostenibles',
    'Consumo Responsable', 'Acción por el Clima', 'Vida Submarina', 'Vida Ecosistemas',
    'Paz y Justicia', 'Alianzas para Objetivos'
  ];

  List<String> _selectedCauses = [];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await _apiService.getProfile();
    if (mounted) {
      setState(() {
        _userData = data;
        _isLoading = false;
        // Incurrimos en las causas guardadas si existen
        _selectedCauses = List<String>.from(data?['causes'] ?? []);
      });
    }
  }

  void _toggleCause(String cause) {
    setState(() {
      if (_selectedCauses.contains(cause)) {
        _selectedCauses.remove(cause);
      } else if (_selectedCauses.length < 3) {
        _selectedCauses.add(cause);
      }
    });
  }

  Future<void> _saveSelection() async {
    final success = await _apiService.saveCauses(_selectedCauses);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Causas actualizadas')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_userData == null) return const Scaffold(body: Center(child: Text('Por favor inicia sesión')));

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            backgroundColor: const Color(0xFF001A4D),
            flexibleSpace: FlexibleSpaceBar(
              background: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const CircleAvatar(radius: 40, backgroundColor: Colors.white10, child: Icon(Icons.person, size: 40)),
                   const SizedBox(height: 12),
                   Text(_userData!['name'] ?? 'Usuario', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                   Text(_userData!['email'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('REGISTRO CONSCIENTE (ODS)', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 8),
                  const Text('Elige hasta 3 causas para apoyar con tu curación musical.', style: TextStyle(color: Colors.white38, fontSize: 12)),
                  const SizedBox(height: 16),
                  
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _odsOptions.map((ods) {
                      final isSelected = _selectedCauses.contains(ods);
                      return ChoiceChip(
                        label: Text(ods, style: TextStyle(fontSize: 10, color: isSelected ? Colors.black : Colors.white)),
                        selected: isSelected,
                        onSelected: (_) => _toggleCause(ods),
                        selectedColor: const Color(0xFF00D1FF),
                        backgroundColor: Colors.white.withOpacity(0.05),
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveSelection,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D1FF), foregroundColor: Colors.black),
                      child: const Text('GUARDAR SELECCIÓN'),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
