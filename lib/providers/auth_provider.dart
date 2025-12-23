import 'package:flutter/material.dart';
import '../config/constants.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Iniciar Sesión
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await pb.collection('users').authWithPassword(email, password);
      return true;
    } catch (e) {
      print(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Registro con Rol
  Future<bool> register(String email, String password, String name, String role) async {
    _isLoading = true;
    notifyListeners();
    try {
      final body = <String, dynamic>{
        "email": email,
        "password": password,
        "passwordConfirm": password,
        "name": name,
        "role": role // 'admin' o 'guest'
      };
      await pb.collection('users').create(body: body);
      return await login(email, password); // Loguear tras registrar
    } catch (e) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Verificar si es admin
  bool get isAdmin {
    return pb.authStore.model?.data['role'] == 'admin';
  }
  
  void logout() {
    pb.authStore.clear();
    notifyListeners();
  }
}