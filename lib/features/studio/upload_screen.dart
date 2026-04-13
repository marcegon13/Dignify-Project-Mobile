import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/api_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final ApiService _apiService = ApiService();
  final _titleController = TextEditingController();
  String _selectedGenre = 'ELECTRONIC';
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  final List<String> _genres = ['ELECTRONIC', 'POP', 'ROCK', 'HIP_HOP', 'LOFI', 'AMBIENT', 'OTHER'];

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac'],
    );
    if (result != null) {
      setState(() => _selectedFile = result.files.first);
    }
  }

  Future<void> _handleUpload() async {
    if (_selectedFile == null || _titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor llena todos los campos')),
      );
      return;
    }
    setState(() => _isUploading = true);
    final success = await _apiService.uploadTrack(
      filePath: _selectedFile!.path!,
      title: _titleController.text,
      genre: _selectedGenre,
    );
    setState(() => _isUploading = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Track subido con éxito!')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al subir el archivo')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('YOUR STUDIO REFI', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('TITLE OF THE WORK'),
            const SizedBox(height: 8),
            _buildTextField(_titleController, 'Ex: Morning in the Forest'),
            const SizedBox(height: 24),
            
            _buildLabel('GENRE'),
            const SizedBox(height: 8),
            _buildDropdown(),
            const SizedBox(height: 32),

            _buildFileSelector(),
            const SizedBox(height: 48),

            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _handleUpload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D1FF),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isUploading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Text('SUBIR A DIGNIFY CLOUD', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5));
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white12),
        filled: true,
        fillColor: Color(0xFF121212),
        contentPadding: const EdgeInsets.all(18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(color: const Color(0xFF121212), borderRadius: BorderRadius.circular(14)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedGenre,
          isExpanded: true,
          dropdownColor: const Color(0xFF121212),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          items: _genres.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
          onChanged: (val) => setState(() => _selectedGenre = val!),
        ),
      ),
    );
  }

  Widget _buildFileSelector() {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: const Color(0xFF00D1FF).withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF00D1FF).withOpacity(0.15), style: BorderStyle.solid),
        ),
        child: Column(
          children: [
            const Icon(Icons.audio_file_outlined, color: Color(0xFF00D1FF), size: 32),
            const SizedBox(height: 16),
            Text(
              _selectedFile != null ? _selectedFile!.name : 'Select Audio File (.mp3, .wav)',
              textAlign: TextAlign.center,
              style: TextStyle(color: _selectedFile != null ? Colors.white : Colors.white24, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
