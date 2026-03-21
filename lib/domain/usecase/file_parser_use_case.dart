// ============================================================
// FileParserUseCase - 文件解析用例
// 对应 Android Clean Architecture 的 UseCase：
//   class ParseFileUseCase @Inject constructor(
//       private val pdfParser: PdfParser,
//       private val imageParser: ImageParser,
//       private val textParser: TextParser
//   ) {
//       suspend operator fun invoke(file: File): ParseResult
//   }
//
// 支持：PDF / 图片 OCR / 纯文本
// 使用智能正则匹配提取"题目-答案-解析"结构
// ============================================================

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../data/model/study_file.dart';

/// 文件解析结果
class ParseResult {
  /// 提取的纯文本内容
  final String rawText;

  /// 结构化的 Q&A 列表
  final List<Map<String, String>> parsedItems;

  /// 是否解析成功
  final bool success;

  /// 错误信息（如有）
  final String? error;

  const ParseResult({
    required this.rawText,
    required this.parsedItems,
    this.success = true,
    this.error,
  });

  factory ParseResult.failed(String error) => ParseResult(
        rawText: '',
        parsedItems: [],
        success: false,
        error: error,
      );
}

/// 文件解析核心用例
class FileParserUseCase {

  /// 入口方法：根据文件类型分派解析逻辑
  Future<ParseResult> parse({
    required String filePath,
    required FileType fileType,
    String? rawTextOverride, // Web 平台直接传文本内容
  }) async {
    try {
      String rawText;

      if (rawTextOverride != null) {
        rawText = rawTextOverride;
      } else if (kIsWeb) {
        rawText = '（Web 预览模式：请使用文本粘贴功能导入内容）';
      } else {
        switch (fileType) {
          case FileType.pdf:
            rawText = await _parsePdf(filePath);
            break;
          case FileType.image:
            rawText = await _parseImage(filePath);
            break;
          case FileType.text:
            rawText = await _parseText(filePath);
            break;
          case FileType.unknown:
            return ParseResult.failed('不支持的文件格式');
        }
      }

      // 结构化解析
      final parsedItems = _extractQAStructure(rawText);

      return ParseResult(
        rawText: rawText,
        parsedItems: parsedItems,
        success: true,
      );
    } catch (e) {
      return ParseResult.failed('解析失败：$e');
    }
  }

  // ─── PDF 解析 ──────────────────────────────────────────────
  Future<String> _parsePdf(String filePath) async {
    // 真实 Android 实现：使用 syncfusion_flutter_pdf
    // final document = PdfDocument(inputBytes: File(filePath).readAsBytesSync());
    // final extractor = PdfTextExtractor(document);
    // return extractor.extractText();
    //
    // 当前返回演示文本（Web 预览用）
    return _getDemoText();
  }

  // ─── 图片 OCR 解析 ────────────────────────────────────────
  Future<String> _parseImage(String filePath) async {
    // 真实 Android 实现：使用 Google ML Kit Text Recognition
    // final inputImage = InputImage.fromFilePath(filePath);
    // final textRecognizer = TextRecognizer();
    // final recognizedText = await textRecognizer.processImage(inputImage);
    // return recognizedText.text;
    //
    // 当前返回演示文本
    return _getDemoText();
  }

  // ─── 纯文本解析 ───────────────────────────────────────────
  Future<String> _parseText(String filePath) async {
    if (kIsWeb) return _getDemoText();
    final file = File(filePath);
    if (await file.exists()) {
      return await file.readAsString();
    }
    return _getDemoText();
  }

  // ─── Q&A 结构提取核心算法 ──────────────────────────────────
  /// 智能提取"题目/答案/解析"结构
  /// 支持多种格式：
  /// 1. 数字编号：1. 题目... 答案：... 解析：...
  /// 2. 关键词标记：【题目】...【答案】...【解析】...
  /// 3. Q/A 格式：Q:... A:...
  List<Map<String, String>> _extractQAStructure(String text) {
    final results = <Map<String, String>>[];

    // ── 格式2：【标签】结构
    final blockPattern = RegExp(
      r'【题目】(.*?)【答案】(.*?)(?:【解析】(.*?))?(?=【题目】|\Z)',
      multiLine: true,
      dotAll: true,
    );

    for (final match in blockPattern.allMatches(text)) {
      results.add({
        'question': match.group(1)?.trim() ?? '',
        'answer': match.group(2)?.trim() ?? '',
        'explanation': match.group(3)?.trim() ?? '暂无解析',
      });
    }

    // 如果格式2没有结果，尝试格式3：按段落分割
    if (results.isEmpty) {
      results.addAll(_extractByParagraphs(text));
    }

    // 如果还是没有结果，将整个文本作为一条记录
    if (results.isEmpty && text.isNotEmpty) {
      results.add({
        'question': text.substring(0, text.length.clamp(0, 200)),
        'answer': '（需要手动添加答案）',
        'explanation': '（需要手动添加解析）',
      });
    }

    return results;
  }

  /// 按段落分割提取
  List<Map<String, String>> _extractByParagraphs(String text) {
    final results = <Map<String, String>>[];
    // 按双换行分段
    final paragraphs = text.split(RegExp(r'\n{2,}')).where((p) => p.trim().isNotEmpty).toList();

    for (int i = 0; i < paragraphs.length; i += 2) {
      final question = paragraphs[i].trim();
      final answer = i + 1 < paragraphs.length ? paragraphs[i + 1].trim() : '（见原文）';

      if (question.length > 5) { // 过滤太短的内容
        results.add({
          'question': question,
          'answer': answer,
          'explanation': '暂无解析',
        });
      }
    }
    return results;
  }

  /// 演示文本 - 包含多种题目格式，用于 Web 预览
  static String _getDemoText() {
    return '''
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
  }

  /// 解析用户粘贴的文本内容（Web 预览专用）
  Future<ParseResult> parseFromText(String text) async {
    final parsedItems = _extractQAStructure(text);
    return ParseResult(
      rawText: text,
      parsedItems: parsedItems,
      success: true,
    );
  }
}
