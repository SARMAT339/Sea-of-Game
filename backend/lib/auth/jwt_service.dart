
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:dotenv/dotenv.dart';

class JwtService {
  static String _getSecret() {
    final env = DotEnv()..load(['../.env']);
    final secret = env['JWT_SECRET'];

    if (secret == null || secret.isEmpty) {
      throw Exception('JWT_SECRET is missing in .env');
    }

    return secret;
  }

  static String generateToken({
    required String userId,
    required String email,
    required String role,
  }) {
    final jwt = JWT({
      'sub': userId,
      'email': email,
      'role': role,
    });

    return jwt.sign(
      SecretKey(_getSecret()),
      expiresIn: const Duration(days: 7),
    );
  }

  static Map<String, dynamic> verifyToken(String token) {
    final jwt = JWT.verify(
      token,
      SecretKey(_getSecret()),
    );

    return Map<String, dynamic>.from(jwt.payload as Map);
  }
}
