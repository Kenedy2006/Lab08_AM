import 'package:flutter/material.dart';

/// Servicio simple de autenticación en memoria.
/// Buenas prácticas: separar la lógica de negocio (servicio) de la UI,
/// exponer estado mediante ChangeNotifier para integrarlo con Provider.
class AuthService extends ChangeNotifier {
  String? _userEmail;

  bool get isLoggedIn => _userEmail != null;
  String? get userEmail => _userEmail;

  /// Simula un login con validación básica y retardo para UX.
  Future<void> login({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 600));

    // Validaciones mínimas
    if (email.isEmpty || password.isEmpty) {
      throw AuthException('Email o contraseña vacíos');
    }

    // Mock: aceptamos cualquier contraseña >=4 y email que contenga @
    if (!email.contains('@') || password.length < 4) {
      throw AuthException('Credenciales inválidas');
    }

    // Establecer usuario
    _userEmail = email;
    notifyListeners();
  }

  Future<void> register({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 700));

    if (email.isEmpty || password.isEmpty) {
      throw AuthException('Email o contraseña vacíos');
    }

    if (!email.contains('@') || password.length < 4) {
      throw AuthException('Datos de registro inválidos');
    }

    // En un servicio real guardarías en backend/DB. Aquí solo logueamos al usuario.
    _userEmail = email;
    notifyListeners();
  }

  Future<void> logout() async {
    _userEmail = null;
    notifyListeners();
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}
