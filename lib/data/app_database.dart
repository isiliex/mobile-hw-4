import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens the SQLite file and creates the table on the first run.
class AppDatabase {
  /// The app uses the default values. Tests pass their own factory and path.
  AppDatabase({DatabaseFactory? factory, String? path})
      : _customFactory = factory,
        _customPath = path;

  static const String tableName = 'ProductTable';
  static const String _fileName = 'barcode_store.db';

  static const String _createTableSql = '''
CREATE TABLE $tableName (
  BarcodeNo   TEXT    NOT NULL PRIMARY KEY,
  ProductName TEXT    NOT NULL,
  Category    TEXT    NOT NULL,
  UnitPrice   REAL    NOT NULL CHECK (UnitPrice > 0),
  TaxRate     INTEGER NOT NULL CHECK (TaxRate BETWEEN 0 AND 100),
  Price       REAL    NOT NULL,
  StockInfo   INTEGER CHECK (StockInfo >= 0)
)
''';

  final DatabaseFactory? _customFactory;
  final String? _customPath;
  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final factory = _customFactory ?? databaseFactory;
    final path =
        _customPath ?? p.join(await factory.getDatabasesPath(), _fileName);
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => db.execute(_createTableSql),
      ),
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
