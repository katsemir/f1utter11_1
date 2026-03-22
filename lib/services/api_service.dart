import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  final http.Client _client = http.Client();

  Future<List<User>> getUsers() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/users'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception(
          'Не вдалося завантажити список користувачів. Код: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Помилка завантаження користувачів: $e');
    }
  }

  Future<User> getUser(int id) async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/users/$id'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception(
          'Не вдалося завантажити користувача. Код: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Помилка завантаження користувача: $e');
    }
  }

  Future<User> createUser(User user) async {
    try {
      final response = await _client
          .post(
        Uri.parse('$_baseUrl/users'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(user.toJson()),
      )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception(
          'Не вдалося створити користувача. Код: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Помилка створення користувача: $e');
    }
  }

  Future<User> updateUser(int id, User user) async {
    try {
      final response = await _client
          .put(
        Uri.parse('$_baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(user.toJson()),
      )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception(
          'Не вдалося оновити користувача. Код: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Помилка оновлення користувача: $e');
    }
  }

  Future<void> deleteUser(int id) async {
    try {
      final response = await _client
          .delete(Uri.parse('$_baseUrl/users/$id'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          'Не вдалося видалити користувача. Код: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Помилка видалення користувача: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}