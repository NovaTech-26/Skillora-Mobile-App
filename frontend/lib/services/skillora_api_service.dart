
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

/// Set this to http://YOUR_LAPTOP_IPV4:8000 before building for a physical phone.
/// Phone and laptop must be on the same Wi-Fi network.
const String skilloraApiBaseUrl = 'http://192.168.1.5:8000';
const Duration _kRequestTimeout = Duration(seconds: 15);

abstract class SkilloraSessionStorage {
  Future<void> write({required String key, required String? value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
}

class _FlutterSecureSessionStorage implements SkilloraSessionStorage {
  const _FlutterSecureSessionStorage(this._storage);
  final FlutterSecureStorage _storage;
  static final Map<String, String> _memoryMirror = <String, String>{};

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _memoryMirror.remove(key);
    } else {
      _memoryMirror[key] = value;
    }
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Keep active session in memory mirror if platform keystore throws.
    }
  }

  @override
  Future<String?> read({required String key}) async {
    try {
      final stored = await _storage.read(key: key);
      if (stored != null && stored.isNotEmpty) {
        _memoryMirror[key] = stored;
        return stored;
      }
    } catch (_) {
      // Fall back to in-memory mirror if keystore throws.
    }
    return _memoryMirror[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _memoryMirror.remove(key);
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Ignore secure storage delete errors on sign out.
    }
  }
}

class SkilloraApiService {
  SkilloraApiService({
    http.Client? client,
    SkilloraSessionStorage? storage,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _sessionStorage = storage ?? const _FlutterSecureSessionStorage(_storage),
        _baseUrl = baseUrl ?? skilloraApiBaseUrl;

  final http.Client _client;
  final SkilloraSessionStorage _sessionStorage;
  final String _baseUrl;

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
    ),
  );
  static const _tokenKey = 'skillora_api_token';
  static const _userIdKey = 'skillora_api_user_id';
  static const _nameKey = 'skillora_api_name';
  static const _emailKey = 'skillora_api_email';

  String get baseUrl => _baseUrl;

  String? resolveMediaUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final normalized = path.startsWith('/') ? path : '/$path';
    return '$_baseUrl$normalized';
  }

  dynamic _tryDecodeJson(String body) {
    if (body.isEmpty) return <String, dynamic>{};
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  Exception _connectionError(Object error) {
    if (error is TimeoutException) {
      return Exception(
        'Connection timed out reaching $_baseUrl. Ensure the backend is running on port 8000 and Windows Firewall allows access on this Wi-Fi network.',
      );
    }
    return Exception(
      'Cannot reach Skillora server at $_baseUrl ($error). Check Wi-Fi, IP address, and Windows Firewall.',
    );
  }

  Future<Map<String, dynamic>> _jsonRequest(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    late http.Response response;
    try {
      switch (method) {
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(_kRequestTimeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(_kRequestTimeout);
          break;
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(_kRequestTimeout);
          break;
        case 'DELETE':
          response =
              await _client.delete(uri, headers: headers).timeout(_kRequestTimeout);
          break;
        default:
          throw Exception('Unsupported request');
      }
    } on TimeoutException catch (e) {
      throw _connectionError(e);
    } on http.ClientException catch (e) {
      throw _connectionError(e);
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw _connectionError(e);
      }
      rethrow;
    }

    final decoded = _tryDecodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = decoded is Map ? decoded['detail'] : null;
      throw Exception(detail?.toString() ?? 'Server error (${response.statusCode})');
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _jsonRequest(
      'POST',
      '/api/auth/register',
      body: {'full_name': name, 'email': email, 'password': password},
    );
    final rawId = result['user_id'];
    final parsedId = rawId is int ? rawId : int.tryParse('${rawId ?? ''}');
    final resolvedName = result['full_name']?.toString() ?? name;
    await login(
      email: email,
      password: password,
      userId: parsedId,
      fullName: resolvedName,
    );
  }

  Future<void> login({
    required String email,
    required String password,
    int? userId,
    String? fullName,
  }) async {
    final result = await _jsonRequest(
      'POST',
      '/api/auth/token',
      body: {'email': email, 'password': password},
    );
    final token = result['access_token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('The server did not return an access token.');
    }

    var resolvedUserId = result['user_id']?.toString() ?? userId?.toString();
    var resolvedName = result['full_name']?.toString() ?? fullName;
    var resolvedEmail = result['email']?.toString() ?? email;

    if (resolvedUserId == null ||
        resolvedUserId.isEmpty ||
        resolvedName == null ||
        resolvedName.isEmpty) {
      final me = await _jsonRequest('GET', '/api/auth/me', token: token);
      resolvedUserId ??= me['user_id']?.toString();
      if (resolvedName == null || resolvedName.isEmpty) {
        resolvedName = me['full_name']?.toString();
      }
      resolvedEmail = me['email']?.toString() ?? resolvedEmail;
    }

    if (resolvedUserId == null || resolvedUserId.isEmpty) {
      throw Exception('Could not determine authenticated user ID.');
    }

    await _sessionStorage.write(key: _tokenKey, value: token);
    await _sessionStorage.write(key: _emailKey, value: resolvedEmail);
    await _sessionStorage.write(key: _userIdKey, value: resolvedUserId);
    if (resolvedName != null && resolvedName.isNotEmpty) {
      await _sessionStorage.write(key: _nameKey, value: resolvedName);
    }
  }

  Future<Map<String, String?>> session() async => {
        'token': await _sessionStorage.read(key: _tokenKey),
        'userId': await _sessionStorage.read(key: _userIdKey),
        'name': await _sessionStorage.read(key: _nameKey),
        'email': await _sessionStorage.read(key: _emailKey),
      };

  Future<Map<String, dynamic>> currentUser() async {
    final s = await session();
    final token = s['token'];
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    return _jsonRequest('GET', '/api/auth/me', token: token);
  }

  Future<Map<String, dynamic>> profile() async {
    final s = await session();
    final id = s['userId'];
    final token = s['token'];
    if (id == null || id.isEmpty || token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    return _jsonRequest('GET', '/api/profile/$id', token: token);
  }

  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? college,
    String? degree,
    String? branch,
    int? graduationYear,
    String? skills,
  }) async {
    final s = await session();
    final id = s['userId'];
    final token = s['token'];
    if (id == null || id.isEmpty || token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    final result = await _jsonRequest(
      'PUT',
      '/api/profile/$id',
      token: token,
      body: {
        'full_name': ?fullName,
        'college': ?college,
        'degree': ?degree,
        'branch': ?branch,
        'graduation_year': ?graduationYear,
        'skills': ?skills,
      },
    );
    final updatedName = result['full_name']?.toString() ?? fullName;
    if (updatedName != null && updatedName.isNotEmpty) {
      await _sessionStorage.write(key: _nameKey, value: updatedName);
    }
    return result;
  }

  Future<Map<String, dynamic>> uploadProfilePicture({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final ext = (fileName.contains('.') ? fileName.split('.').last : '').toLowerCase();
    if (!['jpg', 'jpeg', 'png', 'webp'].contains(ext)) {
      throw Exception('Only JPG, PNG, and WEBP images are accepted.');
    }
    if (bytes.isEmpty) {
      throw Exception('Selected image is empty.');
    }
    if (bytes.length > 5 * 1024 * 1024) {
      throw Exception('Profile picture must be 5 MB or smaller.');
    }

    final s = await session();
    final id = s['userId'];
    final token = s['token'];
    if (id == null || id.isEmpty || token == null || token.isEmpty) {
      throw Exception('Please sign in to update your profile picture.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/api/profile/$id/picture'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: fileName),
    );

    late http.Response response;
    try {
      final streamed = await _client.send(request).timeout(_kRequestTimeout);
      response = await http.Response.fromStream(streamed).timeout(_kRequestTimeout);
    } on TimeoutException catch (e) {
      throw _connectionError(e);
    } on http.ClientException catch (e) {
      throw _connectionError(e);
    }
    final data = _tryDecodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = data is Map ? data['detail'] : null;
      throw Exception(detail?.toString() ?? 'Profile picture upload failed');
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> uploadResume(PlatformFile file) async {
    if (file.bytes == null) throw Exception('Could not read the selected file.');
    final ext = (file.extension ??
            (file.name.contains('.') ? file.name.split('.').last : ''))
        .toLowerCase();
    if (!['pdf', 'docx'].contains(ext)) {
      throw Exception('Only PDF and DOCX files are accepted.');
    }
    if (file.size > 10 * 1024 * 1024) {
      throw Exception('Resume must be 10 MB or smaller.');
    }

    final s = await session();
    final token = s['token'];
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in to upload your resume.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/api/resumes/upload'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      http.MultipartFile.fromBytes('file', file.bytes!, filename: file.name),
    );
    late http.Response response;
    try {
      final streamed = await _client.send(request).timeout(_kRequestTimeout);
      response = await http.Response.fromStream(streamed).timeout(_kRequestTimeout);
    } on TimeoutException catch (e) {
      throw _connectionError(e);
    } on http.ClientException catch (e) {
      throw _connectionError(e);
    }
    final data = _tryDecodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = data is Map ? data['detail'] : null;
      throw Exception(detail?.toString() ?? 'Resume upload failed');
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return <String, dynamic>{};
  }

  Future<void> signOut() async {
    await _sessionStorage.delete(key: _tokenKey);
    await _sessionStorage.delete(key: _userIdKey);
    await _sessionStorage.delete(key: _nameKey);
    await _sessionStorage.delete(key: _emailKey);
  }
}

