import 'package:sqflite/sqflite.dart' as sql;

class SQLHelper {
  // إنشاء جدول المهام
  static Future<void> createTables(sql.Database database) async {
    await database.execute("""
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        title TEXT,
        description TEXT,
        isComplete INTEGER DEFAULT 0
      )
    """);
  }

  // فتح / إنشاء قاعدة البيانات
  static Future<sql.Database> db() async {
    return sql.openDatabase(
      'todo.db',
      version: 1,
      onCreate: (db, version) async {
        await createTables(db);
      },
    );
  }

  // إضافة مهمة جديدة
  static Future<int> createTask(String title, String description) async {
    final db = await SQLHelper.db();
    final data = {
      'title': title,
      'description': description,
      'isComplete': 0
    };
    return await db.insert(
      'tasks',
      data,
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  // جلب جميع المهام
  static Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await SQLHelper.db();
    return db.query('tasks', orderBy: "id DESC");
  }

  // تحديث بيانات المهمة
  static Future<void> updateTask(
      int id, String title, String description, int isComplete) async {
    final db = await SQLHelper.db();
    await db.update(
      'tasks',
      {
        'title': title,
        'description': description,
        'isComplete': isComplete
      },
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // حذف مهمة واحدة
  static Future<void> deleteTask(int id) async {
    final db = await SQLHelper.db();
    await db.delete('tasks', where: "id = ?", whereArgs: [id]);
  }

  // Bonus: حذف كل المهام المكتملة
  static Future<void> deleteCompletedTasks() async {
    final db = await SQLHelper.db();
    await db.delete('tasks', where: "isComplete = ?", whereArgs: [1]);
  }
}
