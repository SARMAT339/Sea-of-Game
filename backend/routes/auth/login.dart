
import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:bcrypt/bcrypt.dart';

import '../../lib/database/database_connection.dart';
import '../../lib/auth/jwt_service.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'message': 'Method not allowed.'},
    );
  }

  try {
    final body = await context.request.json();

    if (body is! Map<String, dynamic>) {
      return Response.json(
        statusCode: 400,
        body: {'message': 'Invalid request body.'},
      );
    }

    final email = body['email']?.toString().trim().toLowerCase() ?? '';
    final password = body['password']?.toString() ?? '';

    if (email.isEmpty || password.isEmpty) {
      return Response.json(
        statusCode: 400,
        body: {'message': 'Email and password are required.'},
      );
    }

    final connection = await DatabaseConnection.getConnection();

    final result = await connection.execute(
      Sql.named('''
        SELECT
          id::text AS id,
          username,
          email,
          password_hash,
          role
        FROM users
        WHERE LOWER(email) = LOWER(@email)
          AND is_active = TRUE
        LIMIT 1
      '''),
      parameters: {
        'email': email,
      },
    );

    if (result.isEmpty) {
      return Response.json(
        statusCode: 401,
        body: {'message': 'Invalid email or password.'},
      );
    }

    final user = result.first.toColumnMap();

    final passwordHash = user['password_hash'].toString();

    if (!BCrypt.checkpw(password, passwordHash)) {
      return Response.json(
        statusCode: 401,
        body: {'message': 'Invalid email or password.'},
      );
    }

    final userId = user['id'].toString();
    final userEmail = user['email'].toString();
    final role = user['role'].toString();

    final token = JwtService.generateToken(
      userId: userId,
      email: userEmail,
      role: role,
    );

    return Response.json(
      body: {
        'status': 'success',
        'message': 'Login successful.',
        'token': token,
        'user': {
          'id': userId,
          'username': user['username'],
          'email': userEmail,
          'role': role,
        },
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {
        'status': 'error',
        'message': 'Login failed.',
      },
    );
  }
}
