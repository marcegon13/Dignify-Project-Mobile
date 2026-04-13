import 'package:flutter/material.dart';
import 'package:dignify/widgets/design_system.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final List<String> _causes = ['Clima', 'Educación', 'Pobreza', 'Salud', 'Justicia'];
  final List<String> _selectedCauses = [];
  DateTime? _birthDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DignifyTheme.background,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: BackgroundBrand(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CREA TU PASAPORTE', style: DignifyTheme.darkTheme.textTheme.headlineLarge?.copyWith(fontSize: 24, letterSpacing: 4)),
              const SizedBox(height: 10),
              const Text('Une tu música a una causa social.', style: TextStyle(color: Colors.white54)),
              const SizedBox(height: 30),
              
              // SECCIÓN ODS (CAUSAS)
              const Text('ELIGE TUS CAUSAS (ODS)', style: TextStyle(fontSize: 12, letterSpacing: 2, color: DignifyTheme.accentCyan, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Wrap(
                spacing: 10,
                children: _causes.map((cause) {
                  final isSelected = _selectedCauses.contains(cause);
                  return ChoiceChip(
                    label: Text(cause),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() {
                        val ? _selectedCauses.add(cause) : _selectedCauses.remove(cause);
                      });
                    },
                    selectedColor: DignifyTheme.accentCobalt,
                    backgroundColor: Colors.white.withOpacity(0.05),
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white54, fontSize: 12),
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 30),
              
              // FECHA DE NACIMIENTO
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime(2000),
                    firstDate: DateTime(1950),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) setState(() => _birthDate = date);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
                  child: Row(
                    children: [
                      const Icon(Icons.cake, color: DignifyTheme.accentCyan, size: 20),
                      const SizedBox(width: 12),
                      Text(_birthDate == null ? 'FECHA DE NACIMIENTO' : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),
              
              // BOTÓN FINAL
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
                    onPressed: () {}, 
                    child: const Text('REGISTRARME AHORA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
