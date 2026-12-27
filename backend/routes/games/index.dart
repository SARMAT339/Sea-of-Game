
import 'package:dart_frog/dart_frog.dart';
import '../../lib/database/database_connection.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  try {
    final connection = await DatabaseConnection.getConnection();

    final result = await connection.execute('''
      SELECT
        g.id::text AS id,
        g.title,
        g.slug,
        g.description,
        g.price::text AS price,
        g.release_date::text AS release_date,
        g.cover_url,
        g.banner_url,
        d.name AS developer_name
      FROM games g
      JOIN developers d ON d.id = g.developer_id
      WHERE g.is_published = TRUE
      ORDER BY g.created_at DESC;
    ''');

    final games = result.map((row) {
      final data = row.toColumnMap();

      return {
        'id': data['id'],
        'title': data['title'],
        'slug': data['slug'],
        'description': data['description'],
        'price': data['price'],
        'release_date': data['release_date'],
        'cover_url': data['cover_url'],
        'banner_url': data['banner_url'],
        'developer': data['developer_name'],
      };
    }).toList();

    return Response.json(
      body: {
        'status': 'success',
        'count': games.length,
        'games': games,
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {
        'status': 'error',
        'message': 'Failed to load games.',
      },
    );
  }
}
