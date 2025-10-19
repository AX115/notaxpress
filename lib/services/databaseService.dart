import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/notaModel.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'notaxpress.db');
      print('📁 Ruta de la base de datos: $path');
      
      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
      );
    } catch (e) {
      print('❌ Error inicializando base de datos: $e');
      rethrow;
    }
  }

  Future<void> _createDatabase(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE notas(
          id TEXT PRIMARY KEY,
          titulo TEXT NOT NULL,
          contenido TEXT NOT NULL,
          categoriaId TEXT,
          fechaCreacion TEXT NOT NULL,
          fechaActualizacion TEXT NOT NULL,
          esFavorita INTEGER NOT NULL
        )
      ''');
      print('✅ Tabla "notas" creada exitosamente');
    } catch (e) {
      print('❌ Error creando tabla: $e');
      rethrow;
    }
  }

  // INSERTAR una nueva nota
  Future<void> insertNota(Nota nota) async {
    try {
      final db = await database;
      await db.insert(
        'notas',
        nota.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('✅ Nota guardada en BD: ${nota.titulo}');
    } catch (e) {
      print('❌ Error insertando nota: $e');
      rethrow;
    }
  }

  // OBTENER todas las notas
  Future<List<Nota>> getNotas() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'notas', 
        orderBy: 'fechaActualizacion DESC'
      );
      print('📝 Notas cargadas de BD: ${maps.length}');
      return List.generate(maps.length, (i) {
        return Nota.fromMap(maps[i]);
      });
    } catch (e) {
      print('❌ Error cargando notas: $e');
      rethrow;
    }
  }

  // ACTUALIZAR una nota
  Future<void> updateNota(Nota nota) async {
    final db = await database;
    await db.update(
      'notas',
      nota.toMap(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  // ELIMINAR una nota
  Future<void> deleteNota(String id) async {
    final db = await database;
    await db.delete(
      'notas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // OBTENER notas favoritas
  Future<List<Nota>> getNotasFavoritas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notas',
      where: 'esFavorita = ?',
      whereArgs: [1],
      orderBy: 'fechaActualizacion DESC'
    );
    return List.generate(maps.length, (i) {
      return Nota.fromMap(maps[i]);
    });
  }

  // BUSCAR notas por texto
  Future<List<Nota>> buscarNotas(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notas',
      where: 'titulo LIKE ? OR contenido LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'fechaActualizacion DESC'
    );
    return List.generate(maps.length, (i) {
      return Nota.fromMap(maps[i]);
    });
  }

  // OBTENER notas por categoría
  Future<List<Nota>> getNotasPorCategoria(String categoria) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notas',
      where: 'categoriaId = ?',
      whereArgs: [categoria],
      orderBy: 'fechaActualizacion DESC'
    );
    return List.generate(maps.length, (i) {
      return Nota.fromMap(maps[i]);
    });
  }

  // OBTENER todas las categorías únicas
  Future<List<String>> getCategorias() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT categoriaId FROM notas WHERE categoriaId IS NOT NULL AND categoriaId != ""'
    );
    return maps.map((map) => map['categoriaId'] as String).toList();
  }
}