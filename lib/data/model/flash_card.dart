// ============================================================
// FlashCard 数据模型
// 对应 Kotlin：
//   data class FlashCard(
//       val id: String,
//       val front: String,   // 问题面
//       val back: String,    // 答案/解析面
//       val mastered: Boolean,
//       val questionId: String
//   )
// ============================================================

import 'package:hive/hive.dart';

part 'flash_card.g.dart';

/// 背诵闪卡实体 - 用于 Anki 风格复习
@HiveType(typeId: 1)
class FlashCard extends HiveObject {
  /// 唯一标识
  @HiveField(0)
  late String id;

  /// 正面（题目）
  @HiveField(1)
  late String front;

  /// 背面（答案 + 解析）
  @HiveField(2)
  late String back;

  /// 是否已掌握
  @HiveField(3)
  late bool mastered;

  /// 关联的题目 ID
  @HiveField(4)
  late String questionId;

  /// 所属资料文件 ID
  @HiveField(5)
  late String sourceFileId;

  /// 最后复习时间
  @HiveField(6)
  late int lastReviewedAt;

  FlashCard({
    required this.id,
    required this.front,
    required this.back,
    this.mastered = false,
    required this.questionId,
    required this.sourceFileId,
    required this.lastReviewedAt,
  });
}
