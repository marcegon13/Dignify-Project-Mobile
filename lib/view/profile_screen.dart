import 'package:flutter/material.dart';
import 'package:dignify/widgets/design_system.dart';
import 'package:dignify/view/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 80),
          const Text('PROFILE', style: TextStyle(fontSize: 10, letterSpacing: 5, color: Colors.white38, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          
          // BLOQUE "MARCEGON13 - VER PASAPORTE" (CLÓN WEB)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Row(
              children: [
                // AVATAR CON BORDE NEÓN
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [DignifyTheme.accentCobalt, DignifyTheme.accentCyan])),
                  child: const CircleAvatar(
                    radius: 25,
                    backgroundImage: NetworkImage('https://github.com/marcegon13.png'), // Intentando cargar tu repo pic
                    backgroundColor: Colors.black,
                  ),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('MARCEGON13', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 2),
                    Text('VER PASAPORTE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: DignifyTheme.accentCyan.withOpacity(0.8), letterSpacing: 1.5)),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          // DIGNIFY SCORE (INFO ADICIONAL)
          _buildInfoRow(Icons.auto_awesome, 'Dignify Score', '1,250 PTS'),
          _buildInfoRow(Icons.public, 'Causas Activas', 'Clima, Educación'),

          const SizedBox(height: 25),
          
          // BANNER "PASAPORTE VERIFICADO" (CLÓN WEB)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: DignifyTheme.accentCobalt.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: DignifyTheme.accentCobalt.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user_rounded, color: DignifyTheme.accentCyan, size: 40),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pasaporte Verificado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Tus descubrimientos quedan estampados en la base de datos inmutable.', style: TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
          
          // BOTÓN CERRAR SESIÓN
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout, color: Colors.redAccent, size: 22),
            title: const Text('CERRAR SESIÓN', style: TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Icon(icon, color: Colors.white24, size: 20),
          const SizedBox(width: 15),
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 13)),
          const Spacer(),
          Text(value, style: const TextStyle(color: DignifyTheme.accentCyan, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}
