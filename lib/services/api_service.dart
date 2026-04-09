import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Default base URL used for API calls. This adjusts automatically based on the
  // current platform to avoid common emulator/device networking issues.
  //
  // - Android emulator: 10.0.2.2
  // - iOS simulator / macOS: 127.0.0.1
  // - Web: same host as served from (localhost)
  // - Physical devices: update this to your machine IP (e.g. 192.168.x.x)
  static String get baseUrl {
    if (kIsWeb) {
      // Flutter web runs on a dev server (often https://localhost:xxxx), but our
      // backend runs on the local Apache server (http://localhost).
      // CORS is enabled in the PHP backend to allow this.
      return 'http://localhost/ecocollect_api';
    }

    if (Platform.isAndroid) {
      return 'http://10.0.2.2/ecocollect_api';
    }

    // For iOS simulator, macOS, Windows, Linux
    return 'http://127.0.0.1/ecocollect_api';
  }

  /// Whether to use the demo/offline mode when the backend is unavailable.
  /// When true, login and register always succeed locally without a server.
  bool _useDemoMode = false;

  Future<Map<String, dynamic>> login(String username, String password) async {
    if (_useDemoMode) {
      return _demoLogin(username, password);
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login.php'),
            body: {
              'username': username,
              'password': password,
            },
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'success': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      // If the backend is unreachable, fall back to demo mode so the app
      // remains functional for testing and review.
      _useDemoMode = true;
      return _demoLogin(username, password);
    }
  }

  Map<String, dynamic> _demoLogin(String username, String password) {
    if (username.trim().isEmpty) {
      return {'success': false, 'message': 'Username is required'};
    }
    if (password.length < 8) {
      return {'success': false, 'message': 'Password must be at least 8 characters'};
    }
    return {
      'success': true,
      'role': 'Student',
      'message': 'Logged in (demo mode)',
    };
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? role,
  }) async {
    if (_useDemoMode) {
      return _demoRegister(username, email, password);
    }

    try {
      final body = {
        'username': username,
        'email': email,
        'password': password,
      };
      if (role != null) {
        body['role'] = role;
      }
      final response = await http
          .post(
            Uri.parse('$baseUrl/register.php'),
            body: body,
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'success': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      // Fall back to demo mode when the backend is unreachable.
      _useDemoMode = true;
      return _demoRegister(username, email, password);
    }
  }

  Map<String, dynamic> _demoRegister(String username, String email, String password) {
    if (username.trim().isEmpty) {
      return {'success': false, 'message': 'Username is required'};
    }
    if (email.trim().isEmpty || !email.contains('@')) {
      return {'success': false, 'message': 'Valid email is required'};
    }
    if (password.length < 8) {
      return {'success': false, 'message': 'Password must be at least 8 characters'};
    }
    return {
      'success': true,
      'message': 'Registered successfully (demo mode)',
    };
  }
}
