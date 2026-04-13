import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dignify/widgets/design_system.dart';
import 'package:dignify/services/api_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _titleController = TextEditingController();
  final _genreController = TextEditingController();
  String? _selectedPath;
  bool isUploading = false;
  final _apiService = ApiService();

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result != null) {
      setState(() {
        _selectedPath = result.files.single.path;
      });
    }
  }

  Future<void> _handleUpload() async {
    if (_selectedPath == null || _titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Completa todos los campos')));
      return;
    }

    setState(() => isUploading = true);
    final success = await _apiService.uploadTrack(
      filePath: _selectedPath!,
      title: _titleController.text,
      genre: _genreController.text,
    );
    setState(() => isUploading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Música subida con éxito!')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al subir. ¿Estás logueado?')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DignifyTheme.background,
      appBar: AppBar(
        title: const Text('UPLOAD MUSIC', style: TextStyle(letterSpacing: 2, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BackgroundBrand(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('COMPARTE TU ARTE', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('Tu música será distribuida en la red ReFi de Dignify.', style: TextStyle(color: Colors.white54)),
              const SizedBox(height: 40),
              
              // SELECTOR DE ARCHIVO
              GestureDetector(
                onTap: _pickFile,
                child: Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: DignifyTheme.accentCyan.withOpacity(0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload_outlined, color: DignifyTheme.accentCyan, size: 40),
                      const SizedBox(height: 10),
                      Text(_selectedPath != null ? 'ARCHIVO SELECCIONADO' : 'TOCA PARA ELEGIR AUDIO', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 25),
              _buildInput(controller: _titleController, label: 'TÍTULO DE LA OBRA'),
              const SizedBox(height: 15),
              _buildInput(controller: _genreController, label: 'GÉNERO (Ej: Techno, ReFi, Ambient)'),
              
              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(colors: [DignifyTheme.accentCobalt, DignifyTheme.accentCyan]),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                    onPressed: isUploading ? null : _handleUpload,
                    child: isUploading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('PUBLICAR AHORA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput({required TextEditingController controller, required String label}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 11),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}
