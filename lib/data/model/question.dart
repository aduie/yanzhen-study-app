// ============================================================
// Question 数据模型
// 对应 Android Kotlin 的 Room Entity：
//   @Entity(tableName = "questions")
//   data class Question(
//       @PrimaryKey val id: String,
//       val questionText: String,
//       val answer: String,
//       val explanation: String,
//       val sourceFileId: String,
//       val createdAt: Long
//   )
// ============================================================

import 'package:hive/hive.dart';

part 'question.g.dart';

/// 题目实体 - 存储解析后的题目信息
@HiveType(typeId: 0)
class Question extends HiveObject {
  /// 唯一标识
  @HiveField(0)
  late String id;

  /// 题目文本内容
  @HiveField(1)
  late String questionText;

  /// 答案
  @HiveField(2)
  late String answer;

  /// 解析说明
  @HiveField(3)
  late String explanation;

  /// 所属资料文件的 ID（关联 StudyFile）
  @HiveField(4)
  late String sourceFileId;

  /// 创建时间戳（毫秒）
  @HiveField(5)
  late int createdAt;

  Question({
    required this.id,
    required this.questionText,
    required this.answer,
    required this.explanation,
    required this.sourceFileId,
    required this.createdAt,
  });
}
