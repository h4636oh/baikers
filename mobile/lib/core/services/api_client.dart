import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/models.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _tokenKey = 'access_token';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<AuthResponse> authGoogle(String idToken) async {
    final response = await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/google'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id_token': idToken}),
    );
    if (response.statusCode != 200) {
      throw Exception('Auth failed: ${response.body}');
    }
    final auth = AuthResponse.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    await saveToken(auth.accessToken);
    return auth;
  }

  Future<UserModel> getMe() async {
    final response = await _client.get(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/me'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) throw Exception('Failed to get profile');
    return UserModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<(SessionModel, String)> createSession() async {
    final response = await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}/sessions'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) throw Exception('Failed to create session');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (
      SessionModel.fromJson(data['session'] as Map<String, dynamic>),
      data['role'] as String,
    );
  }

  Future<(SessionModel, String)> joinSession(String code) async {
    final response = await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}/sessions/${code.toUpperCase()}/join'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) throw Exception('Failed to join session');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (
      SessionModel.fromJson(data['session'] as Map<String, dynamic>),
      data['role'] as String,
    );
  }

  Future<List<MemberModel>> getMembers(String sessionId) async {
    final response = await _client.get(
      Uri.parse('${AppConfig.apiBaseUrl}/sessions/$sessionId/members'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) throw Exception('Failed to get members');
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map((e) => MemberModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<RouteModel> setRoute({
    required String sessionId,
    required double destLat,
    required double destLng,
    List<Map<String, double>> waypoints = const [],
  }) async {
    final response = await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}/sessions/$sessionId/route'),
      headers: await _headers(),
      body: jsonEncode({
        'destination': {'lat': destLat, 'lng': destLng},
        'waypoints': waypoints
            .map((w) => {'lat': w['lat'], 'lng': w['lng']})
            .toList(),
      }),
    );
    if (response.statusCode != 200) throw Exception('Failed to set route');
    return RouteModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> saveRouteHistory(String sessionId) async {
    await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}/sessions/$sessionId/save-route'),
      headers: await _headers(),
      body: jsonEncode({'save_history': true}),
    );
  }
}
