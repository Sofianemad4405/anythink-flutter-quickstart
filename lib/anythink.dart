import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiError implements Exception {
  final int status;
  final bool inactive;
  ApiError(this.status, {this.inactive = false});

  @override
  String toString() => switch (status) {
    400 => 'Check your details and try again.',
    401 => 'Check your credentials or sign in again.',
    403 when inactive =>
      'Project inactive or wrong region API URL. Check Technical Details in Anythink.',
    403 => 'Check registration, email confirmation and project permissions.',
    404 => 'Check the project ID and notes entity.',
    409 => 'This account may already exist.',
    429 => 'Too many requests. Try again later.',
    _ => 'Anythink returned HTTP $status.',
  };
}

class NoteItem {
  final int? id;
  final String content;
  final DateTime? createdAt;

  const NoteItem({this.id, required this.content, this.createdAt});

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    final rawDate = json['created_at'] ?? json['updated_at'];
    return NoteItem(
      id: json['id'] is int ? json['id'] as int : null,
      content: json['content'] as String,
      createdAt: rawDate is String
          ? DateTime.tryParse(rawDate)?.toLocal()
          : null,
    );
  }
}

class UserProfile {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? roleName;

  const UserProfile({this.firstName, this.lastName, this.email, this.roleName});

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    firstName: json['first_name'] as String?,
    lastName: json['last_name'] as String?,
    email: json['email'] as String?,
    roleName: json['role_name'] as String?,
  );

  String get displayName {
    final parts = [
      if (firstName != null && firstName!.trim().isNotEmpty) firstName!.trim(),
      if (lastName != null && lastName!.trim().isNotEmpty) lastName!.trim(),
    ];
    if (parts.isNotEmpty) return parts.join(' ');
    if (email != null && email!.isNotEmpty) return email!.split('@').first;
    return 'App User';
  }

  String get firstLabel {
    if (firstName != null && firstName!.trim().isNotEmpty) {
      return firstName!.trim();
    }
    return displayName;
  }

  String get initials {
    final first = firstName?.trim() ?? '';
    final last = lastName?.trim() ?? '';
    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0]}${last[0]}'.toUpperCase();
    }
    if (first.isNotEmpty) return first[0].toUpperCase();
    if (email != null && email!.isNotEmpty) return email![0].toUpperCase();
    return 'U';
  }
}

class Anythink {
  Anythink(
    this.project,
    this.client,
    this.saveToken, {
    String apiUrl = defaultApiUrl,
  }) : apiUrl = normalizeApiUrl(apiUrl),
       base = '${normalizeApiUrl(apiUrl)}/org/$project';

  static const defaultApiUrl = 'https://api.my.anythink.cloud';
  static const items = '/entities/notes/items';

  static String normalizeApiUrl(String raw) =>
      raw.trim().replaceFirst(RegExp(r'/+$'), '');

  static Uri? tryParseApiUrl(String raw) {
    final cleaned = normalizeApiUrl(raw);
    final uri = Uri.tryParse(cleaned);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri;
  }

  final int project;
  final String apiUrl;
  final String base;
  final http.Client client;
  final Future<void> Function(String?) saveToken;

  String? _access;
  String? _refresh;
  Future<void>? _renewing;
  int _rotationCount = 0;
  DateTime? _lastRotatedAt;

  bool get signedIn => _access != null;
  int get rotationCount => _rotationCount;
  DateTime? get lastRotatedAt => _lastRotatedAt;

  Future<http.Response> _request(
    String path, {
    Map<String, String>? data,
    String? access,
  }) async {
    final uri = Uri.parse('$base$path');
    final headers = {
      if (access != null) 'Authorization': 'Bearer $access',
      if (data != null) 'Content-Type': 'application/json',
    };
    final response =
        await (data == null
                ? client.get(uri, headers: headers)
                : client.post(uri, headers: headers, body: jsonEncode(data)))
            .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiError(
        response.statusCode,
        inactive:
            response.statusCode == 403 &&
            response.body.contains('Organisation not active'),
      );
    }
    return response;
  }

  Future<void> register(
    String first,
    String last,
    String email,
    String password,
  ) async {
    await _request(
      '/auth/v1/register',
      data: {
        'first_name': first,
        'last_name': last,
        'email': email,
        'password': password,
      },
    );
  }

  Future<void> signIn(String email, String password) async {
    await _authenticate('token', {'email': email, 'password': password});
    _rotationCount = 0;
    _lastRotatedAt = null;
  }

  Future<void> _authenticate(String action, Map<String, String> data) async {
    final response = await _request('/auth/v1/$action', data: data);
    final tokens = jsonDecode(utf8.decode(response.bodyBytes));
    final access = tokens['access_token'] as String;
    final refresh = tokens['refresh_token'] as String;
    await saveToken(refresh);
    _access = access;
    _refresh = refresh;
  }

  Future<void> restore(String token) async {
    try {
      await _authenticate('refresh', {'token': token});
      _rotationCount++;
      _lastRotatedAt = DateTime.now();
    } on ApiError catch (error) {
      if (!error.inactive && [400, 401, 403].contains(error.status)) {
        _access = _refresh = null;
        await saveToken(null);
      }
      rethrow;
    }
  }

  Future<void> rotateSession() async {
    final refresh = _refresh;
    if (refresh == null) throw ApiError(401);
    await (_renewing ??= restore(refresh).whenComplete(() => _renewing = null));
  }

  Future<void> signOut() async {
    final token = _refresh;
    _access = _refresh = null;
    _rotationCount = 0;
    _lastRotatedAt = null;
    await saveToken(null);
    if (token != null) {
      try {
        await _request('/auth/v1/logout', data: {'token': token});
      } catch (_) {
        // Local session is already wiped; ignore best-effort remote logout failure.
      }
    }
  }

  Future<http.Response> _authorized(
    String path, {
    Map<String, String>? data,
  }) async {
    final access = _access;
    if (access == null) throw ApiError(401);
    try {
      return await _request(path, access: access, data: data);
    } on ApiError catch (error) {
      if (error.status != 401) rethrow;
      // Each refresh token can only be used once, even across concurrent 401s.
      if (_access == access) {
        final refresh = _refresh;
        if (refresh == null) throw ApiError(401);
        await (_renewing ??= restore(
          refresh,
        ).whenComplete(() => _renewing = null));
      }
      if (_access == null) throw ApiError(401);
      return _request(path, access: _access, data: data);
    }
  }

  Future<UserProfile?> me() async {
    try {
      final response = await _authorized('/users/me');
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map<String, dynamic>) {
        return UserProfile.fromJson(body);
      }
    } catch (_) {
      // Optional metadata endpoint; never block notes access.
    }
    return null;
  }

  Future<List<NoteItem>> notes() async {
    final result = <NoteItem>[];
    for (var page = 1; ; page++) {
      final response = await _authorized(
        '$items?sortBy=id&sortDirection=desc&page=$page&pageSize=100',
      );
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      for (final item in body['items'] as List) {
        result.add(NoteItem.fromJson(item as Map<String, dynamic>));
      }
      if (body['has_next_page'] != true) return result;
    }
  }

  Future<void> add(String content) async {
    await _authorized(items, data: {'content': content});
  }
}
