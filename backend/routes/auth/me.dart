
import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';

import '../../lib/database/database_connection.dart';
import '../../lib/auth/jwt_service.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response.json(
      statusCode: 405,
      body: {'message': 'Method not allowed.'},
    );
  }

  try {
    final authorization =
        context.request.headers['authorization'];

    if (authorization == null ||
        !authorization.startsWith('Bearer ')) {
      return Response.json(
        statusCode: 401,
        body: {'message': 'Authorization token is required.'},
      );
    }

    final token = authorization.substring(7);

    final payload = JwtService.verifyToken(token);
    final userId = payload['sub']?.toString();

    if (userId == null || userId.isEmpty) {
      return Response.json(
        statusCode: 401,
        body: {'message': 'Invalid token.'},
      );
    }

    final connection =
        await DatabaseConnection.getConnection();

    final result = await connection.execute(
      Sql.named('''
        SELECT
          id::text AS id,
          username,
          email,
          role
        FROM users
        WHERE id = @user_id
          AND is_active = TRUE
        LIMIT 1
      '''),
      parameters: {'user_id': userId},
    );

    if (result.isEmpty) {
      return Response.json(
        statusCode: 401,
        body: {'message': 'User not found or inactive.'},
      );
    }

    final user = result.first.toColumnMap();

    return Response.json(
      body: {
        'status': 'success',
        'user': {
          'id': user['id'].toString(),
          'username': user['username'],
          'email': user['email'],
          'role': user['role'],
        },
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 401,
      body: {'message': 'Invalid or expired token.'},
    );
  }
}
