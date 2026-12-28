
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

    final username = body['username']?.toString().trim() ?? '';
    final email = body['email']?.toString().trim().toLowerCase() ?? '';
    final password = body['password']?.toString() ?? '';

    if (username.length < 3 || username.length > 30) {
      return Response.json(
        statusCode: 400,
        body: {'message': 'Username must contain 3-30 characters.'},
      );
    }

    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      return Response.json(
        statusCode: 400,
        body: {'message': 'Username can contain only letters, numbers and underscores.'},
      );
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return Response.json(
        statusCode: 400,
        body: {'message': 'Invalid email address.'},
      );
    }

    if (password.length < 8 || password.length > 72) {
      return Response.json(
        statusCode: 400,
        body: {'message': 'Password must contain 8-72 characters.'},
      );
    }

    final connection = await DatabaseConnection.getConnection();

    final existingUser = await connection.execute(
      Sql.named('''
        SELECT id
        FROM users
        WHERE LOWER(username) = LOWER(@username)
           OR LOWER(email) = LOWER(@email)
        LIMIT 1
      '''),
      parameters: {
        'username': username,
        'email': email,
      },
    );

    if (existingUser.isNotEmpty) {
      return Response.json(
        statusCode: 409,
        body: {'message': 'Username or email is already registered.'},
      );
    }

    final passwordHash = BCrypt.hashpw(
      password,
      BCrypt.gensalt(),
    );

    final result = await connection.execute(
      Sql.named('''
        INSERT INTO users (username, email, password_hash)
        VALUES (@username, @email, @password_hash)
        RETURNING id::text, username, email, role, created_at
      '''),
      parameters: {
        'username': username,
        'email': email,
        'password_hash': passwordHash,
      },
    );

    final user = result.first.toColumnMap();

    final userId = user['id'].toString();
    final userEmail = user['email'].toString();
    final role = user['role'].toString();

    final token = JwtService.generateToken(
      userId: userId,
      email: userEmail,
      role: role,
    );

    return Response.json(
      statusCode: 201,
      body: {
        'status': 'success',
        'message': 'Account created successfully.',
        'token': token,
        'user': {
          'id': userId,
          'username': user['username'],
          'email': userEmail,
          'role': role,
          'created_at': user['created_at'].toString(),
        },
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {
        'status': 'error',
        'message': 'Registration failed.',
      },
    );
  }
}
