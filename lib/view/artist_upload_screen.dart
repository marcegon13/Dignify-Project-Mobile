import 'package:flutter/material.dart';
import 'package:dignify/widgets/design_system.dart';
import 'package:file_picker/file_picker.dart';

class ArtistUploadScreen extends StatefulWidget {
  const ArtistUploadScreen({super.key});
  @override
  State<ArtistUploadScreen> createState() => _ArtistUploadScreenState();
}

class _ArtistUploadScreenState extends State<ArtistUploadScreen> {
  final _titleController = TextEditingController();
  final _bpmController = TextEditingController();
  String _selectedGenre = 'Electronic';
  PlatformFile? _selectedFile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Dignify for Artists', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
      ),
      body: BackgroundBrand(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Column(
                  children: [
                    Text('Dignify for Artists', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 5),
                    Text('Formatos WAV, MP3 o WMA (High Fidelity)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              
              _buildLabel('TÍTULO DEL TRACK'),
              _buildInput(_titleController, 'Ej: Horizonte Persistente'),
              const SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('GÉNERO'),
                        _buildDropdown(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('BPM (OPCIONAL)'),
                        _buildInput(_bpmController, '120'),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              // ÁREA DE "ARRASTRA TU MASTER AQUÍ"
              GestureDetector(
                onTap: _pickFile,
                child: Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.02),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10, style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.audio_file_outlined, color: Colors.white24, size: 40),
                      const SizedBox(height: 15),
                      Text(_selectedFile?.name ?? 'Arrastra tu master aquí', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      const Text('.WAV, .FLAC o .MP3 hasta 50MB', style: TextStyle(color: Colors.white24, fontSize: 10)),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // BOTÓN LANZAR TRACK (CLÓN WEB)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DignifyTheme.accentCobalt,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => _handlePublish(),
                  child: const Text('Lanzar Track en Dignify', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ),
              
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  'Al subir audio directo ("DIGNIFY Provider"), habilitás a tus usuarios el procesamiento de DSP y EQs directos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white24, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 5),
    child: Text(text, style: const TextStyle(fontSize: 10, letterSpacing: 1.5, color: Colors.white54, fontWeight: FontWeight.bold)),
  );

  Widget _buildInput(TextEditingController controller, String hint) => TextField(
    controller: controller,
    style: const TextStyle(color: Colors.white, fontSize: 14),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white10),
      filled: true,
      fillColor: Colors.white.withOpacity(0.03),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DignifyTheme.accentCyan, width: 0.5)),
    ),
  );

  Widget _buildDropdown() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.03),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white10),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: _selectedGenre,
        dropdownColor: Colors.black,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        items: ['Electronic', 'Rock', 'Jazz', 'Pop'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
        onChanged: (v) => setState(() => _selectedGenre = v!),
      ),
    ),
  );

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null) setState(() => _selectedFile = result.files.first);
  }

  void _handlePublish() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Procesando Master en Dignify Cloud...')));
    Navigator.pop(context);
  }
}
