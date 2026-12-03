import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import '../models/models.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class Api {
  static const _tokenKey = 'api_token';
  static const _userKey = 'api_user';
  static String? _token;
  static final ValueNotifier<User?> authState = ValueNotifier(null);
  static User? get currentUser => authState.value;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    if (_token != null && userJson != null) {
      try {
        authState.value = User.fromJson(
          jsonDecode(userJson) as Map<String, dynamic>,
        );
      } catch (_) {
        await logout();
      }
    } else {
      await logout();
    }
  }

  static Future<void> _saveSession(Map<String, dynamic> response) async {
    final token = response['token'] as String?;
    final userData = response['user'];
    if (token == null || userData is! Map<String, dynamic>) {
      throw ApiException('ဆာဗာမှ အကောင့်အချက်အလက် မပြည့်စုံပါ');
    }
    final user = User.fromJson(userData);
    _token = token;
    authState.value = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(userData));
  }

  static Future<void> logout() async {
    _token = null;
    authState.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = Map<String, dynamic>.from(
      await _request(
        'POST',
        '/login',
        body: {'email': email, 'password': password},
        auth: false,
      ),
    );
    await _saveSession(response);
    return response;
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = Map<String, dynamic>.from(
      await _request(
        'POST',
        '/register',
        body: {'name': name, 'email': email, 'password': password},
        auth: false,
      ),
    );
    await _saveSession(response);
    return response;
  }

  static Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final uri = Uri.parse('$apiBaseUrl$path');
    final headers = {'Content-Type': 'application/json'};
    if (auth && _token != null) headers['Authorization'] = 'Bearer $_token';
    http.Response res;
    try {
      switch (method) {
        case 'GET':
          res = await http.get(uri, headers: headers);
          break;
        case 'POST':
          res = await http.post(
            uri,
            headers: headers,
            body: jsonEncode(body ?? {}),
          );
          break;
        case 'PUT':
          res = await http.put(
            uri,
            headers: headers,
            body: jsonEncode(body ?? {}),
          );
          break;
        case 'DELETE':
          res = await http.delete(uri, headers: headers);
          break;
        default:
          throw ApiException('Unknown method');
      }
    } catch (e) {
      throw ApiException('ဆာဗာသို့ ဆက်သွယ်၍မရပါ — $apiBaseUrl');
    }
    final data = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw ApiException(
        data is Map
            ? (data['error'] ?? 'တောင်းဆိုမှု မအောင်မြင်ပါ')
            : 'တောင်းဆိုမှု မအောင်မြင်ပါ',
      );
    }
    return data;
  }

  // ---- Endpoints ----
  static Future<List<Field>> getFields() async =>
      ((await _request('GET', '/fields')) as List)
          .map((e) => Field.fromJson(e))
          .toList();

  static Future<void> addField(Map<String, dynamic> data) =>
      _request('POST', '/fields', body: data);

  static Future<void> updateField(int id, Map<String, dynamic> data) =>
      _request('PUT', '/fields/$id', body: data);

  static Future<void> deleteField(int id) => _request('DELETE', '/fields/$id');

  static Future<List<Planting>> getPlantings() async =>
      ((await _request('GET', '/plantings')) as List)
          .map((e) => Planting.fromJson(e))
          .toList();

  static Future<void> addPlanting(Map<String, dynamic> data) =>
      _request('POST', '/plantings', body: data);

  static Future<void> updatePlanting(int id, Map<String, dynamic> data) =>
      _request('PUT', '/plantings/$id', body: data);

  static Future<void> deletePlanting(int id) =>
      _request('DELETE', '/plantings/$id');

  static Future<List<Expense>> getExpenses() async =>
      ((await _request('GET', '/expenses')) as List)
          .map((e) => Expense.fromJson(e))
          .toList();

  static Future<void> addExpense(Map<String, dynamic> data) =>
      _request('POST', '/expenses', body: data);

  static Future<void> addExpenses(List<Map<String, dynamic>> items) =>
      _request('POST', '/expenses/batch', body: {'items': items});

  static Future<void> updateExpense(int id, Map<String, dynamic> data) =>
      _request('PUT', '/expenses/$id', body: data);

  static Future<void> deleteExpense(int id) =>
      _request('DELETE', '/expenses/$id');

  static Future<List<Sale>> getSales() async =>
      ((await _request('GET', '/sales')) as List)
          .map((e) => Sale.fromJson(e))
          .toList();

  static Future<void> addSale(Map<String, dynamic> data) =>
      _request('POST', '/sales', body: data);

  static Future<void> deleteSale(int id) => _request('DELETE', '/sales/$id');

  static Future<List<SensorReading>> getReadings() async =>
      ((await _request('GET', '/sensor-readings')) as List)
          .map((e) => SensorReading.fromJson(e))
          .toList();

  static Future<void> addReading(Map<String, dynamic> data) =>
      _request('POST', '/sensor-readings', body: data);

  static Future<DashboardSummary> getDashboard() async =>
      DashboardSummary.fromJson(await _request('GET', '/dashboard'));
}
