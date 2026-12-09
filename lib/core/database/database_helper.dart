import 'package:sqflite/sqflite.dart';

/// أسماء الجداول والأعمدة المهمة في مكان واحد.
class DbTables {
  DbTables._();

  static const String children = 'children';
  static const String stages = 'stages';
  static const String stageProgress = 'stage_progress';
  static const String livingTree = 'living_tree_state';
  static const String juzAudio = 'juz_audio_status';
  static const String mistakeLogs = 'mistake_logs';
  static const String srsSchedule = 'srs_schedule';

  // المرحلة الثانية (الإصدار 2)
  static const String recitersDownloads = 'reciters_downloads';
  static const String verseThemes = 'verse_themes';
  static const String wordTimestamps = 'word_timestamps';
  static const String memorizationProgress = 'memorization_progress';
}

/// مساعد قاعدة بيانات SQLite (نمط Singleton) - يعمل دون إنترنت بالكامل.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'quran_kids.db';
  static const int _dbVersion = 2;
  static const int _totalStages = 30; // مرحلة لكل جزء (تبدأ من جزء عمّ)

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      '$dir/$_dbName',
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// ترقية آمنة: كل إصدار جديد يضيف كتلة `if (oldVersion < N)` دون المساس بالبيانات.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      final batch = db.batch();
      _createPhase2Tables(batch);
      await batch.commit(noResult: true);
    }
  }

  /// جداول المرحلة الثانية. تُستخدم في onCreate و onUpgrade (IF NOT EXISTS).
  void _createPhase2Tables(Batch batch) {
    // حالة تحميل صوت كل (قارئ، سورة) للعمل دون إنترنت
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.recitersDownloads} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reciter_id TEXT NOT NULL,
        surah INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'not_downloaded', -- not_downloaded | downloading | downloaded | failed
        total_files INTEGER NOT NULL DEFAULT 0,
        downloaded_files INTEGER NOT NULL DEFAULT 0,
        size_bytes INTEGER NOT NULL DEFAULT 0,
        local_dir TEXT,
        downloaded_at INTEGER,
        UNIQUE (reciter_id, surah)
      )
    ''');

    // التلوين الموضوعي للآيات
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.verseThemes} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        theme_key TEXT NOT NULL,
        theme_label TEXT NOT NULL,
        color_argb INTEGER NOT NULL,
        UNIQUE (surah, ayah)
      )
    ''');

    // توقيت كل كلمة داخل ملف آية (بالملي ثانية) لتظليل الكلمة مع القراءة
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.wordTimestamps} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reciter_id TEXT NOT NULL,
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        word_index INTEGER NOT NULL,
        start_ms INTEGER NOT NULL,
        end_ms INTEGER NOT NULL,
        UNIQUE (reciter_id, surah, ayah, word_index)
      )
    ''');

    // تقدّم الحفظ بالتكرار (آية أو مقطع)
    batch.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.memorizationProgress} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id INTEGER NOT NULL,
        surah INTEGER NOT NULL,
        ayah_from INTEGER NOT NULL,
        ayah_to INTEGER NOT NULL,
        target_repeats INTEGER NOT NULL DEFAULT 10,
        completed_repeats INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'learning', -- learning | memorized
        last_practiced_at INTEGER,
        UNIQUE (child_id, surah, ayah_from, ayah_to),
        FOREIGN KEY (child_id) REFERENCES ${DbTables.children}(id) ON DELETE CASCADE
      )
    ''');

    batch.execute(
        'CREATE INDEX IF NOT EXISTS idx_word_ts_lookup ON ${DbTables.wordTimestamps}(reciter_id, surah, ayah)');
    batch.execute(
        'CREATE INDEX IF NOT EXISTS idx_memorization_child ON ${DbTables.memorizationProgress}(child_id, surah)');
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    // الأطفال
    batch.execute('''
      CREATE TABLE ${DbTables.children} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        avatar TEXT NOT NULL DEFAULT 'lion',
        created_at INTEGER NOT NULL
      )
    ''');

    // المراحل (خريطة المراحل) + النجوم + حالة الفتح
    batch.execute('''
      CREATE TABLE ${DbTables.stages} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id INTEGER NOT NULL,
        stage_no INTEGER NOT NULL,
        juz_number INTEGER NOT NULL,
        is_unlocked INTEGER NOT NULL DEFAULT 0,
        stars INTEGER NOT NULL DEFAULT 0 CHECK (stars BETWEEN 0 AND 3),
        completed_at INTEGER,
        UNIQUE (child_id, stage_no),
        FOREIGN KEY (child_id) REFERENCES ${DbTables.children}(id) ON DELETE CASCADE
      )
    ''');

    // تقدم الحفظ لكل آية
    batch.execute('''
      CREATE TABLE ${DbTables.stageProgress} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id INTEGER NOT NULL,
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'new', -- new | learning | memorized
        best_score REAL NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL,
        UNIQUE (child_id, surah, ayah),
        FOREIGN KEY (child_id) REFERENCES ${DbTables.children}(id) ON DELETE CASCADE
      )
    ''');

    // حالة الشجرة الحية
    batch.execute('''
      CREATE TABLE ${DbTables.livingTree} (
        child_id INTEGER PRIMARY KEY,
        growth_level INTEGER NOT NULL DEFAULT 1,
        water_points INTEGER NOT NULL DEFAULT 0,
        health REAL NOT NULL DEFAULT 1.0, -- 0.0 ذابلة .. 1.0 مزدهرة
        fruits INTEGER NOT NULL DEFAULT 0,
        last_watered_at INTEGER,
        FOREIGN KEY (child_id) REFERENCES ${DbTables.children}(id) ON DELETE CASCADE
      )
    ''');

    // حالة صوت الأجزاء (للحذف التلقائي وتوفير المساحة)
    batch.execute('''
      CREATE TABLE ${DbTables.juzAudio} (
        juz_number INTEGER PRIMARY KEY CHECK (juz_number BETWEEN 1 AND 30),
        status TEXT NOT NULL DEFAULT 'not_downloaded', -- not_downloaded | downloading | downloaded | auto_deleted
        local_path TEXT,
        size_bytes INTEGER NOT NULL DEFAULT 0,
        downloaded_at INTEGER,
        last_played_at INTEGER,
        auto_deleted_at INTEGER
      )
    ''');

    // سجل الأخطاء (حفظ + تجويد)
    batch.execute('''
      CREATE TABLE ${DbTables.mistakeLogs} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id INTEGER NOT NULL,
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        word_index INTEGER,
        mistake_type TEXT NOT NULL, -- memorization | tajweed | pronunciation
        tajweed_rule TEXT,
        expected_text TEXT,
        heard_text TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (child_id) REFERENCES ${DbTables.children}(id) ON DELETE CASCADE
      )
    ''');

    // جدول المراجعة المتباعدة (SRS)
    batch.execute('''
      CREATE TABLE ${DbTables.srsSchedule} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id INTEGER NOT NULL,
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        ease_factor REAL NOT NULL DEFAULT 2.5,
        interval_days INTEGER NOT NULL DEFAULT 0,
        repetitions INTEGER NOT NULL DEFAULT 0,
        due_at INTEGER NOT NULL,
        last_reviewed_at INTEGER,
        UNIQUE (child_id, surah, ayah),
        FOREIGN KEY (child_id) REFERENCES ${DbTables.children}(id) ON DELETE CASCADE
      )
    ''');

    batch.execute(
        'CREATE INDEX idx_srs_due ON ${DbTables.srsSchedule}(child_id, due_at)');
    batch.execute(
        'CREATE INDEX idx_mistakes_child ON ${DbTables.mistakeLogs}(child_id, created_at)');

    _createPhase2Tables(batch);

    // تهيئة الأجزاء الثلاثين
    for (var juz = 1; juz <= 30; juz++) {
      batch.insert(DbTables.juzAudio, {'juz_number': juz});
    }

    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // الأطفال
  // ---------------------------------------------------------------------------

  /// ينشئ طفلاً جديداً مع مراحله وشجرته. المرحلة 1 = جزء عمّ (30) مفتوحة.
  Future<int> createChild(String name, {String avatar = 'lion'}) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;

    return db.transaction<int>((txn) async {
      final childId = await txn.insert(DbTables.children, {
        'name': name,
        'avatar': avatar,
        'created_at': now,
      });

      final batch = txn.batch();
      for (var stageNo = 1; stageNo <= _totalStages; stageNo++) {
        batch.insert(DbTables.stages, {
          'child_id': childId,
          'stage_no': stageNo,
          'juz_number': 31 - stageNo,
          'is_unlocked': stageNo == 1 ? 1 : 0,
        });
      }
      batch.insert(DbTables.livingTree, {'child_id': childId});
      await batch.commit(noResult: true);

      return childId;
    });
  }

  /// يرجع أول طفل، وينشئ طفلاً افتراضياً إن لم يوجد أي طفل.
  Future<int> ensureDefaultChild({String defaultName = 'بطلنا الصغير'}) async {
    final db = await database;
    final rows = await db.query(
      DbTables.children,
      columns: ['id'],
      orderBy: 'id ASC',
      limit: 1,
    );
    if (rows.isNotEmpty) return rows.first['id'] as int;
    return createChild(defaultName);
  }

  Future<String> childName(int childId) async {
    final db = await database;
    final rows = await db.query(
      DbTables.children,
      columns: ['name'],
      where: 'id = ?',
      whereArgs: [childId],
      limit: 1,
    );
    return rows.isEmpty ? '' : rows.first['name'] as String;
  }

  // ---------------------------------------------------------------------------
  // المراحل والنجوم
  // ---------------------------------------------------------------------------

  Future<List<Map<String, Object?>>> getStages(int childId) async {
    final db = await database;
    return db.query(
      DbTables.stages,
      where: 'child_id = ?',
      whereArgs: [childId],
      orderBy: 'stage_no ASC',
    );
  }

  Future<int> totalStars(int childId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(stars), 0) FROM ${DbTables.stages} WHERE child_id = ?',
      [childId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// يسجل نتيجة مرحلة (يحتفظ بأعلى عدد نجوم) ويفتح المرحلة التالية عند النجاح.
  Future<void> completeStage({
    required int childId,
    required int stageNo,
    required int stars,
  }) async {
    final db = await database;
    final safeStars = stars.clamp(0, 3);
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      await txn.rawUpdate(
        '''
        UPDATE ${DbTables.stages}
        SET stars = MAX(stars, ?), completed_at = COALESCE(completed_at, ?)
        WHERE child_id = ? AND stage_no = ?
        ''',
        [safeStars, now, childId, stageNo],
      );
      if (safeStars >= 1) {
        await txn.rawUpdate(
          '''
          UPDATE ${DbTables.stages}
          SET is_unlocked = 1
          WHERE child_id = ? AND stage_no = ?
          ''',
          [childId, stageNo + 1],
        );
      }
    });
  }

  // ---------------------------------------------------------------------------
  // الشجرة الحية
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>> getTreeState(int childId) async {
    final db = await database;
    final rows = await db.query(
      DbTables.livingTree,
      where: 'child_id = ?',
      whereArgs: [childId],
      limit: 1,
    );
    if (rows.isNotEmpty) return rows.first;
    await db.insert(
      DbTables.livingTree,
      {'child_id': childId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return {
      'child_id': childId,
      'growth_level': 1,
      'water_points': 0,
      'health': 1.0,
      'fruits': 0,
      'last_watered_at': null,
    };
  }

  /// يضيف نقاط سقي؛ كل 50 نقطة ترتفع الشجرة مستوى (حتى 10).
  Future<void> addWaterPoints(int childId, int points) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await getTreeState(childId); // يضمن وجود الصف
    await db.rawUpdate(
      '''
      UPDATE ${DbTables.livingTree}
      SET water_points = water_points + ?,
          growth_level = MIN(10, 1 + (water_points + ?) / 50),
          health = 1.0,
          last_watered_at = ?
      WHERE child_id = ?
      ''',
      [points, points, now, childId],
    );
  }

  // ---------------------------------------------------------------------------
  // سجل الأخطاء
  // ---------------------------------------------------------------------------

  Future<int> logMistake({
    required int childId,
    required int surah,
    required int ayah,
    required String mistakeType,
    int? wordIndex,
    String? tajweedRule,
    String? expectedText,
    String? heardText,
  }) async {
    final db = await database;
    return db.insert(DbTables.mistakeLogs, {
      'child_id': childId,
      'surah': surah,
      'ayah': ayah,
      'word_index': wordIndex,
      'mistake_type': mistakeType,
      'tajweed_rule': tajweedRule,
      'expected_text': expectedText,
      'heard_text': heardText,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // ---------------------------------------------------------------------------
  // المراجعة المتباعدة (SM-2 مبسطة)
  // ---------------------------------------------------------------------------

  /// quality من 0 (نسيت) إلى 5 (ممتاز).
  Future<void> reviewAyah({
    required int childId,
    required int surah,
    required int ayah,
    required int quality,
  }) async {
    final db = await database;
    final now = DateTime.now();

    final rows = await db.query(
      DbTables.srsSchedule,
      where: 'child_id = ? AND surah = ? AND ayah = ?',
      whereArgs: [childId, surah, ayah],
      limit: 1,
    );

    var ease = 2.5;
    var interval = 0;
    var reps = 0;
    if (rows.isNotEmpty) {
      ease = (rows.first['ease_factor'] as num).toDouble();
      interval = rows.first['interval_days'] as int;
      reps = rows.first['repetitions'] as int;
    }

    if (quality < 3) {
      reps = 0;
      interval = 1;
    } else {
      reps += 1;
      if (reps == 1) {
        interval = 1;
      } else if (reps == 2) {
        interval = 3;
      } else {
        interval = (interval * ease).round().clamp(1, 365);
      }
      ease += 0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02);
      if (ease < 1.3) ease = 1.3;
    }

    final due = now.add(Duration(days: interval)).millisecondsSinceEpoch;

    await db.insert(
      DbTables.srsSchedule,
      {
        'child_id': childId,
        'surah': surah,
        'ayah': ayah,
        'ease_factor': ease,
        'interval_days': interval,
        'repetitions': reps,
        'due_at': due,
        'last_reviewed_at': now.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> dueReviewCount(int childId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DbTables.srsSchedule} WHERE child_id = ? AND due_at <= ?',
      [childId, DateTime.now().millisecondsSinceEpoch],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // صوت الأجزاء والحذف التلقائي
  // ---------------------------------------------------------------------------

  Future<void> markJuzDownloaded({
    required int juz,
    required String localPath,
    required int sizeBytes,
  }) async {
    final db = await database;
    await db.update(
      DbTables.juzAudio,
      {
        'status': 'downloaded',
        'local_path': localPath,
        'size_bytes': sizeBytes,
        'downloaded_at': DateTime.now().millisecondsSinceEpoch,
        'auto_deleted_at': null,
      },
      where: 'juz_number = ?',
      whereArgs: [juz],
    );
  }

  Future<void> touchJuzPlayed(int juz) async {
    final db = await database;
    await db.update(
      DbTables.juzAudio,
      {'last_played_at': DateTime.now().millisecondsSinceEpoch},
      where: 'juz_number = ?',
      whereArgs: [juz],
    );
  }

  /// الأجزاء المحمّلة التي لم تُشغَّل منذ [days] يوماً (مرشحة للحذف التلقائي).
  Future<List<Map<String, Object?>>> staleJuzAudio({int days = 14}) async {
    final db = await database;
    final cutoff = DateTime.now()
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;
    return db.rawQuery(
      '''
      SELECT * FROM ${DbTables.juzAudio}
      WHERE status = 'downloaded'
        AND COALESCE(last_played_at, downloaded_at, 0) < ?
      ''',
      [cutoff],
    );
  }

  Future<void> markJuzAutoDeleted(int juz) async {
    final db = await database;
    await db.update(
      DbTables.juzAudio,
      {
        'status': 'auto_deleted',
        'local_path': null,
        'size_bytes': 0,
        'auto_deleted_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'juz_number = ?',
      whereArgs: [juz],
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
