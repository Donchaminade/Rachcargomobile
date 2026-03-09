import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion serveur: $e');
    }
  }

  Future<dynamic> post(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: await _getHeaders(),
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion serveur: $e');
    }
  }

  Future<dynamic> put(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: await _getHeaders(),
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion serveur: $e');
    }
  }

  Future<dynamic> delete(String url) async {
    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 10));
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion serveur: $e');
    }
  }

  dynamic _processResponse(http.Response response) {
    // Décodage UTF-8 + nettoyage des caractères parasites PHP (\r\n, BOM, whitespace)
    String body = utf8.decode(response.bodyBytes).trim();

    // Supprimer le BOM UTF-8 s'il est présent
    if (body.startsWith('\uFEFF')) body = body.substring(1);

    // Extraire uniquement la partie JSON valide (entre { } ou [ ])
    final jsonStart = body.indexOf('{');
    final jsonStartArr = body.indexOf('[');
    int start = -1;
    if (jsonStart != -1 && (jsonStartArr == -1 || jsonStart < jsonStartArr)) {
      start = jsonStart;
    } else if (jsonStartArr != -1) {
      start = jsonStartArr;
    }
    if (start > 0) body = body.substring(start);

    try {
      final jsonResponse = jsonDecode(body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonResponse;
      } else {
        final message = jsonResponse['message'] ?? 'Erreur inconnue (${response.statusCode})';
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('Réponse serveur invalide: $e — Corps: ${body.substring(0, body.length.clamp(0, 200))}');
    }
  }
}
