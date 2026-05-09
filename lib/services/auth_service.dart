import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String _baseUrl = 'http://192.168.2.177/api/auth';

const _kAccessToken = 'access_token';
const _kRefreshToken = 'refresh_token';

class AuthResult {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  const AuthResult({required this.success, required this.message, this.data});
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  Map<String, String> get _jsonHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  String _extractMessage(Map<String, dynamic> body) {
    if (body.containsKey('detail')) return body['detail'] as String;
    final errors = <String>[];
    body.forEach((key, value) {
      if (value is List) {
        errors.add('$key: ${value.join(', ')}');
      } else {
        errors.add('$key: $value');
      }
    });
    return errors.join('\n');
  }

  Future<AuthResult> signUp({
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String passwordConfirm,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/signup/'),
        headers: _jsonHeaders,
        body: jsonEncode({
          'email': email.trim(),
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'password': password,
          'password_confirm': passwordConfirm,
        }),
      );
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 201) {
        return AuthResult(success: true, message: body['detail'] as String);
      }
      return AuthResult(success: false, message: _extractMessage(body));
    } catch (e) {
      return AuthResult(success: false, message: 'Network error: $e');
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/signin/'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': email.trim(), 'password': password}),
      );
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kAccessToken, body['access'] as String);
        await prefs.setString(_kRefreshToken, body['refresh'] as String);
        return AuthResult(
          success: true,
          message: 'Signed in successfully.',
          data: body['user'] as Map<String, dynamic>?,
        );
      }
      return AuthResult(success: false, message: _extractMessage(body));
    } catch (e) {
      return AuthResult(success: false, message: 'Network error: $e');
    }
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessToken);
    await prefs.remove(_kRefreshToken);
  }

  Future<bool> isSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kAccessToken);
    return token != null && token.isNotEmpty;
  }
}