
import 'package:postgres/postgres.dart';
import 'package:dotenv/dotenv.dart';

class DatabaseConnection {
  static Connection? _connection;

  static Future<Connection> getConnection() async {
    if (_connection != null && _connection!.isOpen) {
      return _connection!;
    }

    final env = DotEnv()..load(['../.env']);

    final host = env['DB_HOST'] ?? 'localhost';
    final port = int.parse(env['DB_PORT'] ?? '5432');
    final database = env['DB_NAME'] ?? 'sea_of_games';
    final username = env['DB_USER'] ?? 'sea_of_games_user';
    final password = env['DB_PASSWORD'];

    if (password == null || password.isEmpty) {
      throw Exception('DB_PASSWORD is missing in .env');
    }

    _connection = await Connection.open(
      Endpoint(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: const ConnectionSettings(
        sslMode: SslMode.disable,
      ),
    );

    return _connection!;
  }

  static Future<void> closeConnection() async {
    if (_connection != null && _connection!.isOpen) {
      await _connection!.close();
      _connection = null;
    }
  }
}
