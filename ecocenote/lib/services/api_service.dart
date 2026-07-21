// ============================================================================
// CAPA DE SERVICIOS (API LAYER)
// ----------------------------------------------------------------------------
// Este archivo está listo para conectarse al backend Python + Firebase
// (carpeta ecocenote_api/). Solo reemplaza baseUrl por la URL donde
// despliegues ese API. Las llamadas a /favorites y /users incluyen
// automáticamente el ID Token de Firebase Auth del usuario logueado.
// Si el endpoint no responde, cada función cae en datos de demostración
// para que el prototipo siga siendo funcional mientras terminas de
// desplegar tu backend.
// ============================================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cenote.dart';

class CenotesResult {
  final List<Cenote> data;
  final bool fromDemo;
  final String? errorMessage;

  CenotesResult({required this.data, required this.fromDemo, this.errorMessage});
}

class UserProfile {
  final String? email;
  final int ecoPoints;
  final int visitedCount;
  final int favoritesCount;

  UserProfile({
    required this.email,
    required this.ecoPoints,
    required this.visitedCount,
    required this.favoritesCount,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        email: json['email'] as String?,
        ecoPoints: (json['ecoPoints'] as num?)?.toInt() ?? 0,
        visitedCount: (json['visitedCount'] as num?)?.toInt() ?? 0,
        favoritesCount: (json['favoritesCount'] as num?)?.toInt() ?? 0,
      );

  factory UserProfile.empty() => UserProfile(email: null, ecoPoints: 0, visitedCount: 0, favoritesCount: 0);
}

class ApiService {
  // <-- Reemplaza esta URL por la de tu API desplegado (Render/Cloud Run/etc.) -->
  // Debe apuntar a la raíz "/api" del backend en ecocenote_api/, p. ej.:
  // 'https://ecocenote-api.onrender.com/api'
  static const String baseUrl = 'https://TU-ENDPOINT-AQUI.example.com/api';

  static Future<Map<String, String>> _authHeaders() async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ---------------------------------------------------------------------
  // CENOTES (público, no requiere sesión)
  // ---------------------------------------------------------------------
  static Future<CenotesResult> fetchCenotes() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/cenotes')).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
      final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
      final cenotes = decoded.map((e) => Cenote.fromJson(e as Map<String, dynamic>)).toList();
      return CenotesResult(data: cenotes, fromDemo: false);
    } catch (err) {
      // ignore: avoid_print
      print('[EcoCenote] API no disponible, usando datos de demo: $err');
      await Future.delayed(const Duration(milliseconds: 900));
      return CenotesResult(data: demoCenotes, fromDemo: true);
    }
  }

  // ---------------------------------------------------------------------
  // FAVORITOS (requiere sesión — usa el token del usuario actual)
  // ---------------------------------------------------------------------
  static Future<List<String>?> fetchFavoriteIds() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(Uri.parse('$baseUrl/favorites'), headers: headers).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
      final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded.map((e) => e['cenoteId'] as String).toList();
    } catch (err) {
      return null; // el llamador usará el estado local como respaldo
    }
  }

  static Future<bool> saveFavorite(Cenote cenote) async {
    try {
      final headers = await _authHeaders();
      final response = await http
          .post(Uri.parse('$baseUrl/favorites'), headers: headers, body: jsonEncode({'cenoteId': cenote.id}))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200 && response.statusCode != 201) throw Exception('HTTP ${response.statusCode}');
      return true;
    } catch (err) {
      return true; // respaldo local: el prototipo sigue funcionando sin backend
    }
  }

  static Future<bool> deleteFavorite(String cenoteId) async {
    try {
      final headers = await _authHeaders();
      final response =
          await http.delete(Uri.parse('$baseUrl/favorites/$cenoteId'), headers: headers).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
      return true;
    } catch (err) {
      return true;
    }
  }

  // ---------------------------------------------------------------------
  // PERFIL DE USUARIO (requiere sesión)
  // ---------------------------------------------------------------------
  static Future<void> syncUser() async {
    try {
      final headers = await _authHeaders();
      await http.post(Uri.parse('$baseUrl/users/sync'), headers: headers).timeout(const Duration(seconds: 8));
    } catch (err) {
      // Silencioso: si el backend no está disponible, la app sigue funcionando localmente.
    }
  }

  static Future<UserProfile?> fetchProfile() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(Uri.parse('$baseUrl/users/me'), headers: headers).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
      return UserProfile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } catch (err) {
      return null; // el llamador usará el conteo local como respaldo
    }
  }

  static Future<UserProfile?> registerVisit() async {
    try {
      final headers = await _authHeaders();
      final response =
          await http.post(Uri.parse('$baseUrl/users/me/visit'), headers: headers).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
      return UserProfile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } catch (err) {
      return null;
    }
  }
}
