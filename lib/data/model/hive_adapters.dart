// ============================================================
// Hive 手动适配器 - 替代 build_runner 自动生成
// 对应 Android 的 Room TypeConverter
// ============================================================

import 'package:hive/hive.dart';
import 'question.dart';
import 'flash_card.dart';
import 'study_file.dart';

// ─── Question Adapter ───────────────────────────────────────
class QuestionAdapter extends TypeAdapter<Question> {
  @override
  final int typeId = 0;

  @override
  Question read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Question(
      id: fields[0] as String,
      questionText: fields[1] as String,
      answer: fields[2] as String,
      explanation: fields[3] as String,
      sourceFileId: fields[4] as String,
      createdAt: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Question obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.questionText)
      ..writeByte(2)
      ..write(obj.answer)
      ..writeByte(3)
      ..write(obj.explanation)
      ..writeByte(4)
      ..write(obj.sourceFileId)
      ..writeByte(5)
      ..write(obj.createdAt);
  }
}

// ─── FlashCard Adapter ───────────────────────────────────────
class FlashCardAdapter extends TypeAdapter<FlashCard> {
  @override
  final int typeId = 1;

  @override
  FlashCard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FlashCard(
      id: fields[0] as String,
      front: fields[1] as String,
      back: fields[2] as String,
      mastered: fields[3] as bool,
      questionId: fields[4] as String,
      sourceFileId: fields[5] as String,
      lastReviewedAt: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, FlashCard obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.front)
      ..writeByte(2)
      ..write(obj.back)
      ..writeByte(3)
      ..write(obj.mastered)
      ..writeByte(4)
      ..write(obj.questionId)
      ..writeByte(5)
      ..write(obj.sourceFileId)
      ..writeByte(6)
      ..write(obj.lastReviewedAt);
  }
}

// ─── FileType Adapter ────────────────────────────────────────
class FileTypeAdapter extends TypeAdapter<FileType> {
  @override
  final int typeId = 3;

  @override
  FileType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FileType.pdf;
      case 1:
        return FileType.image;
      case 2:
        return FileType.text;
      case 3:
        return FileType.unknown;
      default:
        return FileType.unknown;
    }
  }

  @override
  void write(BinaryWriter writer, FileType obj) {
    switch (obj) {
      case FileType.pdf:
        writer.writeByte(0);
        break;
      case FileType.image:
        writer.writeByte(1);
        break;
      case FileType.text:
        writer.writeByte(2);
        break;
      case FileType.unknown:
        writer.writeByte(3);
        break;
    }
  }
}

// ─── StudyFile Adapter ───────────────────────────────────────
class StudyFileAdapter extends TypeAdapter<StudyFile> {
  @override
  final int typeId = 2;

  @override
  StudyFile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StudyFile(
      id: fields[0] as String,
      name: fields[1] as String,
      path: fields[2] as String,
      type: fields[3] as FileType,
      extractedText: fields[4] as String? ?? '',
      questionCount: fields[5] as int? ?? 0,
      createdAt: fields[6] as int,
      lastStudiedAt: fields[7] as int,
    );
  }

  @override
  void write(BinaryWriter writer, StudyFile obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.path)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.extractedText)
      ..writeByte(5)
      ..write(obj.questionCount)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.lastStudiedAt);
  }
}
