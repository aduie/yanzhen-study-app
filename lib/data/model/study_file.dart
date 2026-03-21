// ============================================================
// StudyFile 数据模型 - 用户导入的学习资料
// 对应 Kotlin：
//   data class StudyFile(
//       val id: String,
//       val name: String,
//       val path: String,
//       val type: FileType,  // PDF / IMAGE / TEXT
//       val extractedText: String,
//       val questionCount: Int,
//       val createdAt: Long
//   )
// ============================================================

import 'package:hive/hive.dart';

part 'study_file.g.dart';

/// 文件类型枚举
@HiveType(typeId: 3)
enum FileType {
  @HiveField(0)
  pdf,
  @HiveField(1)
  image,
  @HiveField(2)
  text,
  @HiveField(3)
  unknown,
}

/// 学习资料文件实体
@HiveType(typeId: 2)
class StudyFile extends HiveObject {
  /// 唯一标识
  @HiveField(0)
  late String id;

  /// 文件名
  @HiveField(1)
  late String name;

  /// 文件路径（或 URI）
  @HiveField(2)
  late String path;

  /// 文件类型
  @HiveField(3)
  late FileType type;

  /// 从文件中提取的纯文本内容
  @HiveField(4)
  late String extractedText;

  /// 解析出的题目数量
  @HiveField(5)
  late int questionCount;

  /// 导入时间戳（毫秒）
  @HiveField(6)
  late int createdAt;

  /// 最后学习时间
  @HiveField(7)
  late int lastStudiedAt;

  StudyFile({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    this.extractedText = '',
    this.questionCount = 0,
    required this.createdAt,
    required this.lastStudiedAt,
  });

  /// 根据文件扩展名判断类型
  static FileType detectType(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    switch (ext) {
      case 'pdf':
        return FileType.pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'bmp':
      case 'webp':
        return FileType.image;
      case 'txt':
      case 'md':
        return FileType.text;
      default:
        return FileType.unknown;
    }
  }

  /// 获取文件类型图标名称（对应 Material Icons）
  String get typeIconName {
    switch (type) {
      case FileType.pdf:
        return 'picture_as_pdf';
      case FileType.image:
        return 'image';
      case FileType.text:
        return 'description';
      case FileType.unknown:
        return 'insert_drive_file';
    }
  }

  /// 获取文件类型显示标签
  String get typeLabel {
    switch (type) {
      case FileType.pdf:
        return 'PDF';
      case FileType.image:
        return '图片';
      case FileType.text:
        return '文本';
      case FileType.unknown:
        return '其他';
    }
  }
}
