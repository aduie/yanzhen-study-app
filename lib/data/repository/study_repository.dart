// ============================================================
// StudyRepository - 数据仓库层
// 对应 Android MVVM 的 Repository 模式：
//   class StudyRepository(
//       private val questionDao: QuestionDao,
//       private val flashCardDao: FlashCardDao,
//       private val studyFileDao: StudyFileDao
//   )
// 封装所有数据访问逻辑，ViewModel 只通过 Repository 访问数据
// ============================================================

import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../model/question.dart';
import '../model/flash_card.dart';
import '../model/study_file.dart';

class StudyRepository {
  final _uuid = const Uuid();

  // ─── StudyFile CRUD ────────────────────────────────────────

  /// 保存学习文件
  Future<void> saveStudyFile(StudyFile file) async {
    await AppDatabase.studyFiles.put(file.id, file);
  }

  /// 获取所有学习文件，按时间倒序（对应 Flow<List<StudyFile>>）
  List<StudyFile> getAllStudyFiles() {
    final files = AppDatabase.studyFiles.values.toList();
    files.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return files;
  }

  /// 根据 ID 获取文件
  StudyFile? getStudyFileById(String id) {
    return AppDatabase.studyFiles.get(id);
  }

  /// 删除学习文件及其关联题目和闪卡
  Future<void> deleteStudyFile(String fileId) async {
    await AppDatabase.studyFiles.delete(fileId);
    // 级联删除关联题目
    final questionsToDelete = AppDatabase.questions.values
        .where((q) => q.sourceFileId == fileId)
        .map((q) => q.id)
        .toList();
    for (final id in questionsToDelete) {
      await AppDatabase.questions.delete(id);
    }
    // 级联删除关联闪卡
    final cardsToDelete = AppDatabase.flashCards.values
        .where((c) => c.sourceFileId == fileId)
        .map((c) => c.id)
        .toList();
    for (final id in cardsToDelete) {
      await AppDatabase.flashCards.delete(id);
    }
  }

  // ─── Question CRUD ─────────────────────────────────────────

  /// 批量保存题目
  Future<void> saveQuestions(List<Question> questions) async {
    final map = {for (var q in questions) q.id: q};
    await AppDatabase.questions.putAll(map);
  }

  /// 根据文件 ID 获取所有题目
  List<Question> getQuestionsByFileId(String fileId) {
    return AppDatabase.questions.values
        .where((q) => q.sourceFileId == fileId)
        .toList();
  }

  /// 获取所有题目
  List<Question> getAllQuestions() {
    return AppDatabase.questions.values.toList();
  }

  /// 获取所有闪卡
  List<FlashCard> getAllFlashCards() {
    return AppDatabase.flashCards.values.toList();
  }

  // ─── FlashCard CRUD ────────────────────────────────────────

  /// 批量保存闪卡
  Future<void> saveFlashCards(List<FlashCard> cards) async {
    final map = {for (var c in cards) c.id: c};
    await AppDatabase.flashCards.putAll(map);
  }

  /// 根据文件 ID 获取闪卡
  List<FlashCard> getFlashCardsByFileId(String fileId) {
    return AppDatabase.flashCards.values
        .where((c) => c.sourceFileId == fileId)
        .toList();
  }

  /// 获取所有未掌握的闪卡
  List<FlashCard> getUnmasteredCards() {
    return AppDatabase.flashCards.values
        .where((c) => !c.mastered)
        .toList();
  }

  /// 更新闪卡掌握状态
  Future<void> updateCardMastered(String cardId, bool mastered) async {
    final card = AppDatabase.flashCards.get(cardId);
    if (card != null) {
      card.mastered = mastered;
      card.lastReviewedAt = DateTime.now().millisecondsSinceEpoch;
      await card.save();
    }
  }

  // ─── 从解析结果生成数据 ────────────────────────────────────

  /// 将解析出的 Q&A 列表转换为 Question + FlashCard 并持久化
  Future<void> generateFromParsedData({
    required String fileId,
    required List<Map<String, String>> parsedItems,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final questions = <Question>[];
    final cards = <FlashCard>[];

    for (final item in parsedItems) {
      final qId = _uuid.v4();
      final cardId = _uuid.v4();

      final question = Question(
        id: qId,
        questionText: item['question'] ?? '',
        answer: item['answer'] ?? '',
        explanation: item['explanation'] ?? '',
        sourceFileId: fileId,
        createdAt: now,
      );

      final card = FlashCard(
        id: cardId,
        front: item['question'] ?? '',
        back: '答案：${item['answer'] ?? ''}\n\n解析：${item['explanation'] ?? '暂无解析'}',
        questionId: qId,
        sourceFileId: fileId,
        lastReviewedAt: now,
      );

      questions.add(question);
      cards.add(card);
    }

    await saveQuestions(questions);
    await saveFlashCards(cards);

    // 更新文件的题目数量
    final file = getStudyFileById(fileId);
    if (file != null) {
      file.questionCount = questions.length;
      await file.save();
    }
  }
}
