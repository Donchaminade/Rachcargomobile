import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiService _apiService = ApiService();

  Future<User> login(String email, String password) async {
    final response = await _apiService.post(ApiConstants.login, {
      'email': email,
      'mot_de_passe': password,
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', response['data']['token']);

    final userJson = response['data']['utilisateur'];
    await prefs.setString('user_data', jsonEncode(userJson));

    return User.fromJson(userJson);
  }

  /// Inscription puis connexion automatique — retourne l'utilisateur authentifié
  Future<User> register(String nom, String email, String password, String tel) async {
    // Step 1: Create the account
    await _apiService.post(ApiConstants.register, {
      'nom': nom,
      'email': email,
      'mot_de_passe': password,
      'telephone': tel,
    });

    // Step 2: Auto-login with the same credentials
    return await login(email, password);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user_data');
    if (userStr != null) {
      return User.fromJson(jsonDecode(userStr));
    }
    return null;
  }
}
