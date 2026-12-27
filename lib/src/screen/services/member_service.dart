import 'package:get_storage/get_storage.dart';
import 'dart:convert';
import '../../providers/models/member.dart';
import '../../providers/models/enum/role.dart';
import '../../services/token_storage.dart';
import 'dto/member_dto.dart';
import 'dto/password_dto.dart';
import 'dto/register_president_result.dart';
import 'middleware/interceptor_http.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';

/// Mot de passe refusé lors d'une confirmation (la session reste valide).
class WrongPasswordException implements Exception {
  const WrongPasswordException();
}

class MemberService {
  final client = ApiClient.client;
  final storage = GetStorage();
  static final String urlApi = '${dotenv.env['API_URL']}/api';
  final _logger = Logger('MemberService');
  static const String KEY_USER_INFO = 'userInfo';
  static const String KEY_TOKEN = TokenStorage.keyToken;
  /// Profil sérialisé par [AuthProvider] (jsonEncode du membre).
  static const String KEY_PROFILE = 'user_profile';

  /// Username connecté depuis le stockage local (`userInfo` ou `user_profile`).
  String? getStoredUsername() {
    final userInfo = storage.read(KEY_USER_INFO);
    if (userInfo is Map) {
      final username = _usernameFromMemberMap(Map<String, dynamic>.from(userInfo));
      if (username != null) return username;
    }

    final profile = storage.read(KEY_PROFILE);
    if (profile is String && profile.isNotEmpty) {
      try {
        final map = jsonDecode(profile) as Map<String, dynamic>;
        return _usernameFromMemberMap(map);
      } catch (_) {
        return null;
      }
    }
    if (profile is Map) {
      return _usernameFromMemberMap(Map<String, dynamic>.from(profile));
    }
    return null;
  }

  String? _usernameFromMemberMap(Map<String, dynamic> memberMap) {
    final user = memberMap['user'];
    if (user is! Map) return null;
    final username = user['username'];
    if (username is String && username.trim().isNotEmpty) {
      return username.trim();
    }
    return null;
  }

  Future<void> init() async {
    final base = dotenv.env['API_URL']?.trim();
    if (base == null || base.isEmpty) {
      throw Exception('API_URL is not set in .env file');
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      // Validation des paramètres d'entrée
      if (username.trim().isEmpty || password.trim().isEmpty) {
        _logger.warning('Username or password is empty');
        return false;
      }

      final response = await client.post(
        Uri.parse('$urlApi/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username.trim(),
          'password': password,
        }),
      );

      _logger.info('Login response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['token'] != null && data['token'].toString().isNotEmpty) {
          await TokenStorage.instance.write(data['token'].toString());
          final mustChange = data['mustChangePassword'] == true ||
              data['must_change_password'] == true;
          await TokenStorage.instance.setMustChangePassword(mustChange);
          storage.write('login_username', username.trim());
          _logger.info('Token saved successfully');
          return true;
        } else {
          _logger.warning('Token is null or empty in response');
          return false;
        }
      } else {
        _logger.warning('Login failed with status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _logger.severe('Login error: $e');
      return false;
    }
  }

  Future<Member?> getProfile() async {
    try {
      if (!(await hasValidToken())) {
        throw Exception('Token invalide');
      }

      final response = await client.get(
        headers: {
          'Authorization': 'Bearer ${getToken()}',
        },
        Uri.parse('$urlApi/member'),
      );
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final member = Member.fromJson(jsonDecode(response.body));
        final profileJson = jsonEncode(member.toJson());
        storage.write(KEY_USER_INFO, member.toJson());
        storage.write(KEY_PROFILE, profileJson);
        return member;
      }
      return null;
    } catch (e) {
      _logger.severe('Error getting profile: $e');
      return null;
    }
  }

  Future<bool> hasConnectedMemberInfo() async {
    final storageUserInfo = await storage.read(KEY_USER_INFO);
    return storageUserInfo != null;
  }

  Future<void> updateMemberInfo(CreateMemberDto member) async {
    final response = await client.patch(
      Uri.parse('$urlApi/member'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(member.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception(
          'Erreur lors de la mise à jour du profil (${response.statusCode})');
    }
  }

  /// Supprime définitivement le compte connecté après confirmation par mot de
  /// passe. Lève [WrongPasswordException] si le mot de passe est refusé.
  Future<void> deleteAccount(String password) async {
    final response = await client.post(
      Uri.parse('$urlApi/member/delete-account'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'password': password}),
    );
    if (response.statusCode == 400) {
      throw const WrongPasswordException();
    }
    if (response.statusCode != 200) {
      throw Exception(
          'Erreur lors de la suppression du compte (${response.statusCode})');
    }
  }

  Future<User?> getUserByUsername(String username) async {
    final response =
        await client.get(Uri.parse('$urlApi/auth/username/$username'));
    if (response.statusCode == 200 &&
        response.body.isNotEmpty &&
        response.body != 'null') {
      return User.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<Member?> getMemberByUsername(String username) async {
    final response =
        await client.get(Uri.parse('$urlApi/member/username/$username'));
    if (response.statusCode == 200 &&
        response.body.isNotEmpty &&
        response.body != 'null') {
      return Member.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  // Récupérer le token (cache mémoire après [TokenStorage.init])
  String? getToken() {
    return TokenStorage.instance.token;
  }

  // Vérifier si l'utilisateur est connecté
  bool isLoggedIn() {
    return TokenStorage.instance.hasToken;
  }

  // Déconnexion
  void logout() {
    TokenStorage.instance.clear();
    storage.remove(KEY_USER_INFO);
    storage.remove(KEY_PROFILE);
  }

  Future<bool> hasValidToken() async {
    final token = TokenStorage.instance.token;
    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      final response = await ApiClient.fastClient.post(
        Uri.parse('$urlApi/auth/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token.toString()}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        _logger.warning(
            'Token verification failed: status=${response.statusCode}, '
            'body=${response.body}');
        return false;
      }

      if (response.body.isEmpty) {
        return false;
      }

      final decodedResponse = jsonDecode(response.body);
      return decodedResponse is Map && decodedResponse['valid'] == true;
    } catch (e) {
      _logger.severe('Error verifying token: $e');
      return false;
    }
  }

  Future<bool> register(CreateMemberDto memberDto) async {
    try {
      final response = await client.post(
        Uri.parse('$urlApi/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(memberDto.toJson()),
      );
      return response.statusCode == 201;
    } catch (e) {
      _logger.severe('Error during registration: $e');
      return false;
    }
  }

  Future<RegisterPresidentResult> registerPresident(
      CreateMemberDto memberDto) async {
    try {
      final response = await ApiClient.fastClient.post(
        Uri.parse('$urlApi/member/register-president'),
        body: jsonEncode(memberDto.toJson()),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      String? errorCode;
      String? username;
      var emailSent = false;

      if (response.body.isNotEmpty) {
        try {
          final body = jsonDecode(response.body);
          if (body is Map) {
            if (body['message'] is String) {
              errorCode = body['message'] as String;
            }
            if (body['username'] is String) {
              username = body['username'] as String;
            } else {
              final user = body['user'];
              if (user is Map && user['username'] is String) {
                username = user['username'] as String;
              }
            }
            if (body['emailSent'] == true) {
              emailSent = true;
            }
          }
        } catch (_) {
          // Corps non JSON, ignorer
        }
      }

      if (response.statusCode != 201) {
        _logger.warning(
            'registerPresident failed: status=${response.statusCode}, '
            'errorCode=$errorCode, body=${response.body}');
      }

      return RegisterPresidentResult(
        statusCode: response.statusCode,
        errorCode: errorCode,
        username: username,
        emailSent: emailSent,
      );
    } catch (e) {
      _logger.severe('Error during registration: $e');
      return const RegisterPresidentResult(statusCode: 500);
    }
  }

  Future<void> updateMemberRoles(int memberId, List<Role> roles) async {
    try {
      if (!(await hasValidToken())) {
        throw Exception('Token invalide');
      }

      final response = await client.put(
        Uri.parse('$urlApi/member/$memberId/roles'),
        headers: {
          'Authorization': 'Bearer ${getToken()}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'roles':
              roles.map((role) => role.toString().split('.').last).toList(),
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur lors de la mise à jour des rôles');
      }
    } catch (e) {
      _logger.severe('Error updating member roles: $e');
      rethrow;
    }
  }

  // Méthodes pour la gestion des mots de passe
  Future<void> changePassword(ChangePasswordDto passwordDto) async {
    try {
      if (!(await hasValidToken())) {
        throw Exception('Token invalide');
      }

      final response = await client.post(
        Uri.parse('$urlApi/auth/change-password'),
        headers: {
          'Authorization': 'Bearer ${getToken()}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(passwordDto.toJson()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Erreur lors du changement de mot de passe');
      }
      await TokenStorage.instance.setMustChangePassword(false);
    } catch (e) {
      _logger.severe('Error changing password: $e');
      rethrow;
    }
  }

  static const String _forgotPasswordGenericMessage =
      'Si un compte existe pour cet identifiant, un email de réinitialisation a été envoyé.';

  Future<String> forgotPassword(ForgotPasswordDto forgotPasswordDto) async {
    try {
      final response = await client.post(
        Uri.parse('$urlApi/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(forgotPasswordDto.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.isNotEmpty) {
          try {
            final data = jsonDecode(response.body);
            if (data is Map && data['message'] is String) {
              return data['message'] as String;
            }
          } catch (_) {
            // Corps non JSON, message générique
          }
        }
        return _forgotPasswordGenericMessage;
      }

      final errorBody = response.body;
      throw Exception(
          'Erreur lors de la demande de réinitialisation: $errorBody');
    } catch (e) {
      _logger.severe('Error requesting password reset: $e');
      rethrow;
    }
  }

  Future<void> resetPassword(ResetPasswordDto resetPasswordDto) async {
    try {
      final response = await client.post(
        Uri.parse('$urlApi/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(resetPasswordDto.toJson()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorBody = response.body;
        throw Exception('Erreur lors de la réinitialisation: $errorBody');
      }
    } catch (e) {
      _logger.severe('Error resetting password: $e');
      rethrow;
    }
  }
}
