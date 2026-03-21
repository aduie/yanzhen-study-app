// ============================================================
// StudyViewModel - 核心 ViewModel
// 对应 Android Kotlin ViewModel：
//   class StudyViewModel @ViewModelInject constructor(
//       private val repository: StudyRepository,
//       private val fileParserUseCase: FileParserUseCase
//   ) : ViewModel() {
//       val studyFiles: StateFlow<List<StudyFile>> = ...
//       val questions: StateFlow<List<Question>> = ...
//       val flashCards: StateFlow<List<FlashCard>> = ...
//
//       fun importFile(uri: Uri) { viewModelScope.launch { ... } }
//       fun generateCards(fileId: String) { ... }
//   }
//
// Flutter 使用 ChangeNotifier + Provider 实现相同的响应式数据流
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/model/question.dart';
import '../data/model/flash_card.dart';
import '../data/model/study_file.dart';
import '../data/repository/study_repository.dart';
import '../domain/usecase/file_parser_use_case.dart';
/// 导入状态枚举（对应 Android 的 sealed class）
enum ImportState {
  idle,
  loading,
  parsing,
  success,
  error,
}

/// 核心 ViewModel（对应 Android ViewModel + StateFlow）
class StudyViewModel extends ChangeNotifier {
  final StudyRepository _repository;
  final FileParserUseCase _fileParser;
  final _uuid = const Uuid();

  StudyViewModel({
    StudyRepository? repository,
    FileParserUseCase? fileParser,
  })  : _repository = repository ?? StudyRepository(),
        _fileParser = fileParser ?? FileParserUseCase() {
    _loadData();
  }

  // ─── State（对应 StateFlow）────────────────────────────────
  List<StudyFile> _studyFiles = [];
  List<Question> _questions = [];
  List<FlashCard> _flashCards = [];
  ImportState _importState = ImportState.idle;
  String _errorMessage = '';
  StudyFile? _selectedFile;
  int _currentCardIndex = 0;

  // ─── Getters（对应 StateFlow.value）───────────────────────
  List<StudyFile> get studyFiles => _studyFiles;
  List<Question> get questions => _questions;
  List<FlashCard> get flashCards => _flashCards;
  ImportState get importState => _importState;
  String get errorMessage => _errorMessage;
  StudyFile? get selectedFile => _selectedFile;
  int get currentCardIndex => _currentCardIndex;
  bool get isLoading => _importState == ImportState.loading ||
                        _importState == ImportState.parsing;

  // ─── 初始化加载（对应 init { viewModelScope.launch { ... } }）
  void _loadData() {
    _studyFiles = _repository.getAllStudyFiles();
    _questions = _repository.getAllQuestions();
    _flashCards = _repository.getAllFlashCards();
    notifyListeners();
  }

  // ─── 导入文件（对应 suspend fun importFile）──────────────
  Future<void> importFromText(String text, String fileName) async {
    _setImportState(ImportState.loading);

    try {
      // 1. 解析文本内容
      _setImportState(ImportState.parsing);
      final result = await _fileParser.parseFromText(text);

      if (!result.success) {
        _setError(result.error ?? '解析失败');
        return;
      }

      // 2. 创建 StudyFile 记录
      final fileId = _uuid.v4();
      final now = DateTime.now().millisecondsSinceEpoch;
      final studyFile = StudyFile(
        id: fileId,
        name: fileName.isEmpty ? '导入的文本_${_formatDate(now)}' : fileName,
        path: 'text://$fileId',
        type: FileType.text,
        extractedText: result.rawText,
        questionCount: result.parsedItems.length,
        createdAt: now,
        lastStudiedAt: now,
      );

      // 3. 保存到数据库
      await _repository.saveStudyFile(studyFile);

      // 4. 生成题目和闪卡
      await _repository.generateFromParsedData(
        fileId: fileId,
        parsedItems: result.parsedItems,
      );

      // 5. 刷新数据
      _loadData();
      _selectedFile = studyFile;
      _setImportState(ImportState.success);
    } catch (e) {
      _setError('导入失败：$e');
    }
  }

  /// 导入演示数据（快速体验）
  Future<void> importDemoData() async {
    const demoText = '''
【题目】计算机网络中，TCP 和 UDP 的主要区别是什么？
【答案】TCP 是面向连接的、可靠的传输协议；UDP 是无连接的、不可靠但速度快的协议。
【解析】TCP 提供三次握手建立连接，保证数据有序、不丢失；适合文件传输、HTTP 等。UDP 无需建立连接，延迟低，适合实时音视频、DNS 查询等。

【题目】什么是操作系统的死锁？死锁产生的四个必要条件是什么？
【答案】死锁是多个进程因互相等待对方释放资源而陷入无限等待的状态。四个条件：互斥条件、请求与保持、不可剥夺、循环等待。
【解析】四个条件同时满足才会产生死锁。预防死锁只需破坏其中一个条件即可。常见策略：资源有序分配（破坏循环等待）、银行家算法（避免死锁）。

【题目】简述 HTTP 和 HTTPS 的区别。
【答案】HTTP 是超文本传输协议，明文传输；HTTPS 是 HTTP + SSL/TLS 加密，提供数据加密、身份验证和数据完整性保护。
【解析】HTTPS 默认端口 443，HTTP 默认端口 80。HTTPS 需要 CA 证书，建立连接时需要 TLS 握手，会有一定性能开销，但现代硬件加速后影响已很小。

【题目】什么是数据库的 ACID 特性？
【答案】原子性（Atomicity）、一致性（Consistency）、隔离性（Isolation）、持久性（Durability）。
【解析】原子性：事务要么全部成功，要么全部回滚。一致性：事务前后数据库状态保持一致。隔离性：并发事务互不影响。持久性：提交后数据永久保存。

【题目】排序算法中，时间复杂度为 O(n log n) 的算法有哪些？
【答案】归并排序、快速排序（平均）、堆排序。
【解析】归并排序和堆排序最坏情况也是 O(n log n)，而快速排序最坏为 O(n²)（数据有序时）。归并排序是稳定排序，堆排序和快排是不稳定排序。
''';
    await importFromText(demoText, '计算机基础真题示例');
  }

  /// 选择要学习的文件
  void selectFile(StudyFile file) {
    _selectedFile = file;
    _questions = _repository.getQuestionsByFileId(file.id);
    _flashCards = _repository.getFlashCardsByFileId(file.id);
    _currentCardIndex = 0;
    notifyListeners();
  }

  /// 获取指定文件的闪卡
  List<FlashCard> getCardsForFile(String fileId) {
    return _repository.getFlashCardsByFileId(fileId);
  }

  /// 获取指定文件的题目
  List<Question> getQuestionsForFile(String fileId) {
    return _repository.getQuestionsByFileId(fileId);
  }

  // ─── 闪卡操作 ─────────────────────────────────────────────

  /// 标记闪卡为已掌握/未掌握
  Future<void> toggleCardMastered(String cardId) async {
    final card = _flashCards.firstWhere((c) => c.id == cardId);
    await _repository.updateCardMastered(cardId, !card.mastered);
    _loadData();
  }

  /// 下一张卡片
  void nextCard() {
    if (_currentCardIndex < _flashCards.length - 1) {
      _currentCardIndex++;
      notifyListeners();
    }
  }

  /// 上一张卡片
  void previousCard() {
    if (_currentCardIndex > 0) {
      _currentCardIndex--;
      notifyListeners();
    }
  }

  /// 跳到指定卡片
  void jumpToCard(int index) {
    if (index >= 0 && index < _flashCards.length) {
      _currentCardIndex = index;
      notifyListeners();
    }
  }

  // ─── 删除操作 ──────────────────────────────────────────────
  Future<void> deleteFile(String fileId) async {
    await _repository.deleteStudyFile(fileId);
    if (_selectedFile?.id == fileId) {
      _selectedFile = null;
    }
    _loadData();
  }

  // ─── 统计数据 ──────────────────────────────────────────────
  int get totalQuestions => _repository.getAllQuestions().length;
  int get masteredCards => _repository.getAllFlashCards()
      .where((c) => c.mastered).length;
  int get totalCards => _repository.getAllFlashCards().length;

  double get masteryRate =>
      totalCards == 0 ? 0.0 : masteredCards / totalCards;

  // ─── 私有工具方法 ──────────────────────────────────────────
  void _setImportState(ImportState state) {
    _importState = state;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _importState = ImportState.error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    _importState = ImportState.idle;
    notifyListeners();
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.month}月${date.day}日';
  }
}
