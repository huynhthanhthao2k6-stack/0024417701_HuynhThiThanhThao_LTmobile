import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/cat_fact.dart';

class ApiService {
  static const String _authBaseUrl =
      'http://restapi.adequateshop.com/api/authaccount';

  // BƯỚC 1: Lấy dữ liệu ngẫu nhiên bằng GET
  static Future<String?> getRandomFact() async {
    final url = Uri.parse('https://catfact.ninja/fact');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final catFact = CatFact.fromJson(data);
        return catFact.fact;
      } else {
        throw Exception('Lỗi máy chủ: Mã ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Không có kết nối Internet. Vui lòng kiểm tra mạng.');
    } on TimeoutException {
      throw Exception('Kết nối quá thời gian chờ. Vui lòng thử lại.');
    } on FormatException {
      throw Exception('Dữ liệu trả về không đúng định dạng JSON.');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi: $e');
    }
  }

  // BƯỚC 3.1: Đăng ký tài khoản bằng POST
  static Future<Map<String, dynamic>> registerAPI({
    required String name,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_authBaseUrl/registration');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final Map<String, dynamic> result = jsonDecode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          result['code'] == 0 &&
          result['data'] != null) {
        return {'success': true, 'message': 'Đăng ký thành công!'};
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Đăng ký thất bại!',
        };
      }
    } on SocketException {
      return {'success': false, 'message': 'Không có kết nối mạng.'};
    } on TimeoutException {
      return {'success': false, 'message': 'Máy chủ phản hồi quá lâu.'};
    } on FormatException {
      return {'success': false, 'message': 'Phản hồi từ máy chủ không hợp lệ.'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }

  // BƯỚC 3.2: Đăng nhập bằng POST
  static Future<Map<String, dynamic>> loginAPI({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_authBaseUrl/login');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      final Map<String, dynamic> result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['code'] == 0 &&
          result['data'] != null) {
        return {'success': true, 'message': 'Đăng nhập thành công!'};
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Sai email hoặc mật khẩu!',
        };
      }
    } on SocketException {
      return {'success': false, 'message': 'Không có kết nối mạng.'};
    } on TimeoutException {
      return {'success': false, 'message': 'Máy chủ phản hồi quá lâu.'};
    } on FormatException {
      return {'success': false, 'message': 'Phản hồi từ máy chủ không hợp lệ.'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }
}
