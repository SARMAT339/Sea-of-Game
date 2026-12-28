import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import 'token_storage.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String baseUrl = 'http://localhost:8080';

  User? _currentUser;

  User? get currentUser => _currentUser;

  bool get isAuthenticated => _currentUser != null;

  // Регистрация
  Future<User> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    return _handleAuthResponse(response);
  }

  // Авторизация
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    return _handleAuthResponse(response);
  }

  // Обработка ответа сервера
  Future<User> _handleAuthResponse(
    http.Response response,
  ) async {
    final Map<String, dynamic> data =
        jsonDecode(response.body);

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        data['message'] ?? 'Ошибка авторизации.',
      );
    }

    final token = data['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Сервер не вернул токен.');
    }

    final user = User.fromJson(data['user']);

    await TokenStorage.instance.saveToken(token);

    _currentUser = user;

    return user;
  }

  // Выход из аккаунта
  Future<void> logout() async {
    await TokenStorage.instance.deleteToken();
    _currentUser = null;
  }

  // Получение сохранённого токена
  Future<String?> getToken() async {
    return TokenStorage.instance.getToken();
  }

  // Восстановление токена при запуске приложения
  Future<bool> restoreSession() async {
    final token = await TokenStorage.instance.getToken();

    if (token == null || token.isEmpty) {
      _currentUser = null;
      return false;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        await logout();
        return false;
      }

      final data = jsonDecode(response.body)
          as Map<String, dynamic>;

      _currentUser = User.fromJson(data['user']);

      return true;
    } catch (_) {
      return false;
    }
  }
}