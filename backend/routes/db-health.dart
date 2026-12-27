
import 'package:dart_frog/dart_frog.dart';
import '../lib/database/database_connection.dart';

Future<Response> onRequest(RequestContext context) async {
  try {
    final connection = await DatabaseConnection.getConnection();

    await connection.execute('SELECT 1');

    return Response.json(
      body: {
        'status': 'success',
        'message': 'Database connection established!',
        'database': 'sea_of_games',
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {
        'status': 'error',
        'message': 'Database connection failed.',
      },
    );
  }
}
