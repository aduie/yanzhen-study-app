// ============================================================
// AppDatabase - Hive 数据库初始化
// 对应 Android Room 的：
//   @Database(entities = [Question::class, FlashCard::class, StudyFile::class],
//             version = 1)
//   abstract class AppDatabase : RoomDatabase()
// ============================================================

import 'package:hive_flutter/hive_flutter.dart';
import '../model/question.dart';
import '../model/flash_card.dart';
import '../model/study_file.dart';
import '../model/hive_adapters.dart';

/// Hive 数据库管理类 - 单例模式
class AppDatabase {
  static bool _initialized = false;

  /// Box 名称常量（对应 Room 的 tableName）
  static const String questionsBox = 'questions';
  static const String flashCardsBox = 'flash_cards';
  static const String studyFilesBox = 'study_files';

  /// 初始化 Hive 数据库，注册所有类型适配器
  static Future<void> initialize() async {
    if (_initialized) return;

    await Hive.initFlutter();

    // 注册类型适配器（对应 Room 的 TypeConverter）
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(QuestionAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(FlashCardAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(StudyFileAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(FileTypeAdapter());
    }

    // 打开所有 Box（对应 Room 的打开数据库连接）
    await Hive.openBox<Question>(questionsBox);
    await Hive.openBox<FlashCard>(flashCardsBox);
    await Hive.openBox<StudyFile>(studyFilesBox);

    _initialized = true;
  }

  /// 获取题目 Box
  static Box<Question> get questions => Hive.box<Question>(questionsBox);

  /// 获取闪卡 Box
  static Box<FlashCard> get flashCards => Hive.box<FlashCard>(flashCardsBox);

  /// 获取学习文件 Box
  static Box<StudyFile> get studyFiles => Hive.box<StudyFile>(studyFilesBox);

  /// 清空所有数据（重置用）
  static Future<void> clearAll() async {
    await questions.clear();
    await flashCards.clear();
    await studyFiles.clear();
  }
}
