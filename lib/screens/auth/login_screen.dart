import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../client/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Clave para validar el formulario
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  // Estado local
  bool _isLogin = true; // true = Login, false = Registro
  String _selectedRole = 'guest'; // Valor por defecto: invitado

  // Opciones de roles según el documento (Admin / Invitado)
  final List<DropdownMenuItem<String>> _roleItems = [
    const DropdownMenuItem(value: 'guest', child: Text('Invitado')),
    const DropdownMenuItem(value: 'admin', child: Text('Administrador')),
  ];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    bool success;

    if (_isLogin) {
      // Lógica de Login
      success = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
    } else {
      // Lógica de Registro (Email, Pass, Nombre, Rol)
      success = await authProvider.register(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
        _selectedRole,
      );
    }

    if (success && mounted) {
      // Si fue exitoso, vamos al Home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (mounted) {
      // Si falló, mostramos error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isLogin 
            ? 'Error al iniciar sesión. Verifica tus credenciales.' 
            : 'Error al registrarse. El email podría estar en uso.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Escuchamos el provider solo para saber si está cargando (isLoading)
    final isLoading = Provider.of<AuthProvider>(context).isLoading;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo o Título
                const Icon(Icons.movie_filter, size: 80, color: Colors.indigo),
                const SizedBox(height: 10),
                Text(
                  _isLogin ? 'Bienvenido a MultiCines' : 'Crear Cuenta',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),

                // --- Campos Comunes (Email y Password) ---
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo Electrónico',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || !value.contains('@'))
                      ? 'Ingresa un correo válido'
                      : null,
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.length < 6)
                      ? 'Mínimo 6 caracteres'
                      : null,
                ),
                const SizedBox(height: 15),

                // --- Campos Exclusivos de Registro ---
                if (!_isLogin) ...[
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre Completo',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 15),
                  
                  // Selección de Rol (Requerimiento: Admin vs Invitado)
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    items: _roleItems,
                    onChanged: (value) => setState(() => _selectedRole = value!),
                    decoration: const InputDecoration(
                      labelText: 'Selecciona tu Rol',
                      prefixIcon: Icon(Icons.admin_panel_settings),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                ],

                const SizedBox(height: 10),

                // --- Botón de Acción ---
                ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _isLogin ? 'INICIAR SESIÓN' : 'REGISTRARSE',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),

                // --- Switch Login/Registro ---
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin; // Alternar modo
                      _formKey.currentState?.reset(); // Limpiar errores
                    });
                  },
                  child: Text(
                    _isLogin
                        ? '¿No tienes cuenta? Regístrate aquí'
                        : '¿Ya tienes cuenta? Inicia sesión',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}