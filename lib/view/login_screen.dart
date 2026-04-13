import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dignify/widgets/design_system.dart';
import 'package:dignify/services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BackgroundBrand(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              Text('BIENVENIDO', style: DignifyTheme.darkTheme.textTheme.headlineLarge?.copyWith(fontSize: 28, letterSpacing: 8)),
              const SizedBox(height: 10),
              const Text('Accede a tu pasaporte musical', style: TextStyle(color: Colors.white54, letterSpacing: 1)),
              const SizedBox(height: 40),
              
              // INPUTS CON ESTILO WEB
              _buildInput(controller: _emailController, label: 'EMAIL', icon: Icons.alternate_email),
              const SizedBox(height: 15),
              _buildInput(controller: _passwordController, label: 'CONTRASEÑA', icon: Icons.lock_outline, isPassword: true),
              
              const SizedBox(height: 30),
              
              // BOTÓN AZUL COBALTO (IGUAL A TU CAPTURA)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(colors: [DignifyTheme.accentCobalt, DignifyTheme.accentCyan]),
                    boxShadow: [BoxShadow(color: DignifyTheme.accentCobalt.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () => _handleLogin(),
                    child: isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('INICIAR SESIÓN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ),
                ),
              ),
              
              const SizedBox(height: 25),
              TextButton(
                onPressed: () {}, 
                child: const Text('¿NO TIENES CUENTA? REGÍSTRATE', style: TextStyle(color: DignifyTheme.accentCyan, fontSize: 12, letterSpacing: 1)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput({required TextEditingController controller, required String label, required IconData icon, bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 12, letterSpacing: 2),
        prefixIcon: Icon(icon, color: DignifyTheme.accentCyan, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.white10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: DignifyTheme.accentCyan, width: 0.5)),
      ),
    );
  }

  Future<void> _handleLogin() async {
    setState(() => isLoading = true);
    final result = await _apiService.login(_emailController.text, _passwordController.text);
    setState(() => isLoading = false);

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sesión Iniciada')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al iniciar sesión')));
    }
  }
}
