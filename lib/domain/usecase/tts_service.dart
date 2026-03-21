// ============================================================
// TtsService - 文字转语音服务
// 对应 Android 原生 TextToSpeech：
//   class TtsService(private val context: Context) {
//       private val tts: TextToSpeech = TextToSpeech(context) { status -> ... }
//       fun speak(text: String) { tts.speak(text, QUEUE_FLUSH, null, null) }
//       fun stop() { tts.stop() }
//       fun setSpeechRate(rate: Float) { tts.setSpeechRate(rate) }
//   }
//
// Flutter 实现使用 flutter_tts 包，API 与原生 TTS 完全对应
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// TTS 播放状态
enum TtsState {
  playing,
  stopped,
  paused,
  continued,
}

/// TTS 语音服务 - 封装 TextToSpeech 功能
class TtsService extends ChangeNotifier {
  late FlutterTts _flutterTts;

  TtsState _ttsState = TtsState.stopped;
  bool _initialized = false;
  double _speechRate = 0.5;  // 语速：0.0 ~ 1.0
  double _volume = 1.0;       // 音量
  double _pitch = 1.0;        // 音调
  String _currentText = '';
  int _currentIndex = 0;
  List<String> _paragraphs = [];

  /// 当前播放状态
  TtsState get ttsState => _ttsState;

  /// 是否正在播放
  bool get isPlaying => _ttsState == TtsState.playing;

  /// 当前语速
  double get speechRate => _speechRate;

  /// 当前文本
  String get currentText => _currentText;

  /// 当前播放的段落索引
  int get currentIndex => _currentIndex;

  /// 总段落数
  int get totalParagraphs => _paragraphs.length;

  TtsService() {
    _initTts();
  }

  /// 初始化 TTS 引擎（对应 Android TextToSpeech 的初始化回调）
  Future<void> _initTts() async {
    _flutterTts = FlutterTts();

    // 设置中文语言（对应 tts.setLanguage(Locale("zh", "CN"))）
    await _flutterTts.setLanguage('zh-CN');
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.setVolume(_volume);
    await _flutterTts.setPitch(_pitch);

    // 监听播放完成（对应 OnUtteranceProgressListener）
    _flutterTts.setCompletionHandler(() {
      _onSpeakCompleted();
    });

    // 监听播放开始
    _flutterTts.setStartHandler(() {
      _ttsState = TtsState.playing;
      notifyListeners();
    });

    // 监听错误
    _flutterTts.setErrorHandler((message) {
      debugPrint('TTS Error: $message');
      _ttsState = TtsState.stopped;
      notifyListeners();
    });

    _initialized = true;
    notifyListeners();
  }

  /// 播放文本（对应 tts.speak(text, QUEUE_FLUSH, null, utteranceId)）
  Future<void> speak(String text) async {
    if (!_initialized || text.isEmpty) return;

    _currentText = text;
    // 将文本按句子分段
    _paragraphs = _splitIntoParagraphs(text);
    _currentIndex = 0;

    await _speakCurrentParagraph();
  }

  /// 播放当前段落
  Future<void> _speakCurrentParagraph() async {
    if (_currentIndex >= _paragraphs.length) {
      _ttsState = TtsState.stopped;
      notifyListeners();
      return;
    }

    final paragraph = _paragraphs[_currentIndex];
    if (paragraph.trim().isEmpty) {
      _currentIndex++;
      await _speakCurrentParagraph();
      return;
    }

    _ttsState = TtsState.playing;
    notifyListeners();
    await _flutterTts.speak(paragraph);
  }

  /// 播放完成回调
  void _onSpeakCompleted() {
    _currentIndex++;
    if (_currentIndex < _paragraphs.length) {
      _speakCurrentParagraph();
    } else {
      _ttsState = TtsState.stopped;
      _currentIndex = 0;
      notifyListeners();
    }
  }

  /// 暂停（对应 tts.stop() 后记录位置）
  Future<void> pause() async {
    await _flutterTts.pause();
    _ttsState = TtsState.paused;
    notifyListeners();
  }

  /// 停止播放（对应 tts.stop()）
  Future<void> stop() async {
    await _flutterTts.stop();
    _ttsState = TtsState.stopped;
    _currentIndex = 0;
    notifyListeners();
  }

  /// 继续播放
  Future<void> resume() async {
    if (_paragraphs.isEmpty) return;
    await _speakCurrentParagraph();
  }

  /// 播放/暂停切换
  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await pause();
    } else if (_ttsState == TtsState.paused && _currentText.isNotEmpty) {
      await resume();
    }
  }

  /// 设置语速（对应 tts.setSpeechRate(rate)，Android 范围 0~3，这里归一化为 0~1）
  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.1, 1.0);
    await _flutterTts.setSpeechRate(_speechRate);
    notifyListeners();
  }

  /// 获取语速标签
  String get speechRateLabel {
    if (_speechRate <= 0.3) return '慢速';
    if (_speechRate <= 0.5) return '正常';
    if (_speechRate <= 0.7) return '较快';
    return '快速';
  }

  /// 跳转到指定段落
  Future<void> jumpToParagraph(int index) async {
    await _flutterTts.stop();
    _currentIndex = index.clamp(0, _paragraphs.length - 1);
    await _speakCurrentParagraph();
  }

  /// 下一段
  Future<void> next() async {
    await _flutterTts.stop();
    _currentIndex = (_currentIndex + 1).clamp(0, _paragraphs.length - 1);
    await _speakCurrentParagraph();
  }

  /// 上一段
  Future<void> previous() async {
    await _flutterTts.stop();
    _currentIndex = (_currentIndex - 1).clamp(0, _paragraphs.length - 1);
    await _speakCurrentParagraph();
  }

  /// 将文本按句子分段
  List<String> _splitIntoParagraphs(String text) {
    // 按句子标点分割（。！？\n）
    final sentences = text.split(RegExp(r'(?<=[。！？\.\!\?])|(?=\n)'));
    final result = <String>[];

    String buffer = '';
    for (final sentence in sentences) {
      buffer += sentence;
      // 每 2~3 句合为一段
      if (buffer.length > 50 || sentence.contains('\n')) {
        if (buffer.trim().isNotEmpty) {
          result.add(buffer.trim());
        }
        buffer = '';
      }
    }
    if (buffer.trim().isNotEmpty) {
      result.add(buffer.trim());
    }

    return result.where((s) => s.isNotEmpty).toList();
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }
}
