// ============================================================
// AudioScreen - 有声学习页
// 功能：
//   1. 文本内容展示（高亮当前播放段落）
//   2. 播放控制：播放/暂停/上一段/下一段
//   3. 语速调节（0.1x ~ 1.0x）
//   4. 后台播放支持（通过 TtsService 维持状态）
//
// 对应 Android MediaPlayer + TextToSpeech 的 UI 层
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/study_view_model.dart';
import '../../domain/usecase/tts_service.dart';
import '../theme/app_theme.dart';
import '../components/common_widgets.dart';

/// 有声学习主界面
class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    // 音波动画
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _waveAnimation = CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<StudyViewModel, TtsService>(
      builder: (context, vm, tts, _) {
        final selectedFile = vm.selectedFile;
        final text = selectedFile?.extractedText ?? '';

        return Scaffold(
          backgroundColor: AppTheme.backgroundGray,
          appBar: _buildAppBar(context, vm),
          body: text.isEmpty
              ? _buildEmptyState(context, vm)
              : _buildAudioView(context, vm, tts, text),
        );
      },
    );
  }

  // ─── AppBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context, StudyViewModel vm) {
    return AppBar(
      title: const Text('有声学习'),
      actions: [
        // 语速选择
        Padding(
          padding: const EdgeInsets.only(right: AppTheme.spacing16),
          child: Consumer<TtsService>(
            builder: (_, tts, __) => TextButton(
              onPressed: () => _showSpeedPicker(context, tts),
              child: Text(
                tts.speechRateLabel,
                style: const TextStyle(
                  fontSize: AppTheme.fontS,
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── 空状态 ───────────────────────────────────────────────
  Widget _buildEmptyState(BuildContext context, StudyViewModel vm) {
    return EmptyState(
      icon: Icons.volume_up_rounded,
      title: '选择资料开始听讲',
      subtitle: '从首页导入文本内容后，点击选择资料即可开始有声学习',
      action: Column(
        children: [
          ElevatedButton.icon(
            onPressed: () => vm.importDemoData(),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('导入演示数据'),
          ),
        ],
      ),
    );
  }

  // ─── 主体内容 ─────────────────────────────────────────────
  Widget _buildAudioView(
    BuildContext context,
    StudyViewModel vm,
    TtsService tts,
    String text,
  ) {
    return Column(
      children: [
        // 资料选择器
        if (vm.studyFiles.isNotEmpty)
          _buildFileSelector(context, vm, tts),

        // 音波动画 + 播放状态
        _buildAudioVisualizer(tts),

        // 文本内容区域
        Expanded(
          child: _buildTextContent(tts, text),
        ),

        // 播放控制面板
        _buildPlayerControls(context, vm, tts, text),

        const SizedBox(height: AppTheme.spacing16),
      ],
    );
  }

  // ─── 文件选择器 ───────────────────────────────────────────
  Widget _buildFileSelector(
    BuildContext context,
    StudyViewModel vm,
    TtsService tts,
  ) {
    return Container(
      color: AppTheme.backgroundWhite,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing16,
        vertical: AppTheme.spacing12,
      ),
      child: Row(
        children: [
          const Icon(Icons.folder_open_rounded, size: 18, color: AppTheme.textSecondary),
          const SizedBox(width: AppTheme.spacing8),
          Expanded(
            child: Text(
              vm.selectedFile?.name ?? '请选择资料',
              style: const TextStyle(
                fontSize: AppTheme.fontM,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: () => _showFilePicker(context, vm, tts),
            child: const Text('切换'),
          ),
        ],
      ),
    );
  }

  // ─── 音波可视化 ───────────────────────────────────────────
  Widget _buildAudioVisualizer(TtsService tts) {
    return Container(
      color: AppTheme.backgroundWhite,
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacing24),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 外圈动画
            if (tts.isPlaying)
              AnimatedBuilder(
                animation: _waveAnimation,
                builder: (_, __) => Container(
                  width: 120 + _waveAnimation.value * 30,
                  height: 120 + _waveAnimation.value * 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryBlue.withValues(
                      alpha: 0.05 + _waveAnimation.value * 0.05,
                    ),
                  ),
                ),
              ),
            // 中圈
            if (tts.isPlaying)
              AnimatedBuilder(
                animation: _waveAnimation,
                builder: (_, __) => Container(
                  width: 90 + _waveAnimation.value * 20,
                  height: 90 + _waveAnimation.value * 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryBlue.withValues(
                      alpha: 0.08 + _waveAnimation.value * 0.05,
                    ),
                  ),
                ),
              ),
            // 中心图标
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tts.isPlaying ? AppTheme.primaryBlue : AppTheme.backgroundGray,
                boxShadow: tts.isPlaying ? AppTheme.strongShadow : [],
              ),
              child: Icon(
                tts.isPlaying
                    ? Icons.graphic_eq_rounded
                    : Icons.volume_up_outlined,
                color: tts.isPlaying ? Colors.white : AppTheme.textHint,
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── 文本内容 ─────────────────────────────────────────────
  Widget _buildTextContent(TtsService tts, String text) {
    // 将文本切分为段落用于高亮显示
    final paragraphs = text
        .split(RegExp(r'\n{1,}'))
        .where((p) => p.trim().isNotEmpty)
        .toList();

    return Container(
      margin: const EdgeInsets.all(AppTheme.spacing16),
      padding: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(color: AppTheme.surfaceBorder),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.article_rounded, size: 16, color: AppTheme.textSecondary),
              const SizedBox(width: AppTheme.spacing8),
              const Text(
                '文本内容',
                style: TextStyle(
                  fontSize: AppTheme.fontS,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const Spacer(),
              if (tts.totalParagraphs > 0)
                Text(
                  '${tts.currentIndex + 1} / ${tts.totalParagraphs} 段',
                  style: const TextStyle(
                    fontSize: AppTheme.fontXS,
                    color: AppTheme.textHint,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing12),
          const Divider(color: AppTheme.surfaceBorder),
          const SizedBox(height: AppTheme.spacing8),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                children: paragraphs.asMap().entries.map((entry) {
                  final i = entry.key;
                  final para = entry.value;
                  final isCurrentParagraph = tts.isPlaying &&
                      i < tts.totalParagraphs &&
                      i == tts.currentIndex;

                  return Container(
                    margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing8,
                      vertical: AppTheme.spacing4,
                    ),
                    decoration: isCurrentParagraph
                        ? BoxDecoration(
                            color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppTheme.radiusS),
                            border: Border(
                              left: BorderSide(
                                color: AppTheme.primaryBlue,
                                width: 3,
                              ),
                            ),
                          )
                        : null,
                    child: Text(
                      para,
                      style: TextStyle(
                        fontSize: AppTheme.fontM,
                        color: isCurrentParagraph
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        fontWeight: isCurrentParagraph
                            ? FontWeight.w500
                            : FontWeight.w400,
                        height: 1.7,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── 播放控制面板 ─────────────────────────────────────────
  Widget _buildPlayerControls(
    BuildContext context,
    StudyViewModel vm,
    TtsService tts,
    String text,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
      padding: const EdgeInsets.all(AppTheme.spacing20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: AppTheme.surfaceBorder),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          // 进度显示
          if (tts.totalParagraphs > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '第 ${tts.currentIndex + 1} 段',
                  style: const TextStyle(
                    fontSize: AppTheme.fontXS, color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  '共 ${tts.totalParagraphs} 段',
                  style: const TextStyle(
                    fontSize: AppTheme.fontXS, color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              child: LinearProgressIndicator(
                value: tts.totalParagraphs > 0
                    ? (tts.currentIndex + 1) / tts.totalParagraphs
                    : 0,
                backgroundColor: AppTheme.surfaceBorder,
                valueColor: const AlwaysStoppedAnimation(AppTheme.primaryBlue),
                minHeight: 4,
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
          ],

          // 控制按钮行
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 上一段
              _ControlButton(
                icon: Icons.skip_previous_rounded,
                onTap: () => tts.previous(),
                size: 44,
              ),
              // 播放/暂停（主按钮）
              _ControlButton(
                icon: tts.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                onTap: () {
                  if (!tts.isPlaying && tts.ttsState == TtsState.stopped) {
                    tts.speak(text);
                  } else {
                    tts.togglePlayPause();
                  }
                },
                size: 64,
                isPrimary: true,
              ),
              // 下一段
              _ControlButton(
                icon: Icons.skip_next_rounded,
                onTap: () => tts.next(),
                size: 44,
              ),
            ],
          ),

          const SizedBox(height: AppTheme.spacing16),

          // 语速控制
          _buildSpeedControl(tts),
        ],
      ),
    );
  }

  // ─── 语速控制 ─────────────────────────────────────────────
  Widget _buildSpeedControl(TtsService tts) {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.speed_rounded, size: 16, color: AppTheme.textSecondary),
            const SizedBox(width: AppTheme.spacing8),
            const Text(
              '语速',
              style: TextStyle(
                fontSize: AppTheme.fontS,
                color: AppTheme.textSecondary,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing8, vertical: 3,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: Text(
                tts.speechRateLabel,
                style: const TextStyle(
                  fontSize: AppTheme.fontXS,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: tts.speechRate,
          min: 0.1,
          max: 1.0,
          divisions: 9,
          activeColor: AppTheme.primaryBlue,
          inactiveColor: AppTheme.surfaceBorder,
          onChanged: (v) => tts.setSpeechRate(v),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('慢速', style: TextStyle(fontSize: AppTheme.fontXS, color: AppTheme.textHint)),
            const Text('正常', style: TextStyle(fontSize: AppTheme.fontXS, color: AppTheme.textHint)),
            const Text('快速', style: TextStyle(fontSize: AppTheme.fontXS, color: AppTheme.textHint)),
          ],
        ),
      ],
    );
  }

  // ─── 弹窗 ─────────────────────────────────────────────────
  void _showSpeedPicker(BuildContext context, TtsService tts) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundWhite,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusXL),
          ),
        ),
        padding: const EdgeInsets.all(AppTheme.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '语速设置',
              style: TextStyle(
                fontSize: AppTheme.fontL,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppTheme.spacing20),
            for (final item in [
              (label: '0.5x 慢速', value: 0.3),
              (label: '0.75x 较慢', value: 0.4),
              (label: '1.0x 正常', value: 0.5),
              (label: '1.5x 较快', value: 0.7),
              (label: '2.0x 快速', value: 1.0),
            ])
              ListTile(
                title: Text(item.label),
                trailing: tts.speechRate == item.value
                    ? const Icon(Icons.check_rounded, color: AppTheme.primaryBlue)
                    : null,
                onTap: () {
                  tts.setSpeechRate(item.value);
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: AppTheme.spacing8),
          ],
        ),
      ),
    );
  }

  void _showFilePicker(
    BuildContext context,
    StudyViewModel vm,
    TtsService tts,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundWhite,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusXL),
          ),
        ),
        padding: const EdgeInsets.all(AppTheme.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '选择学习资料',
              style: TextStyle(
                fontSize: AppTheme.fontL,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            ...vm.studyFiles.map((file) => ListTile(
              leading: const Icon(Icons.description_rounded),
              title: Text(file.name),
              subtitle: Text('${file.questionCount} 道题'),
              trailing: vm.selectedFile?.id == file.id
                  ? const Icon(Icons.check_rounded, color: AppTheme.primaryBlue)
                  : null,
              onTap: () {
                tts.stop();
                vm.selectFile(file);
                Navigator.pop(context);
              },
            )),
            const SizedBox(height: AppTheme.spacing8),
          ],
        ),
      ),
    );
  }
}

// ─── 控制按钮组件 ─────────────────────────────────────────────
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final bool isPrimary;

  const _ControlButton({
    required this.icon,
    required this.onTap,
    required this.size,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isPrimary ? AppTheme.primaryBlue : AppTheme.backgroundGray,
          shape: BoxShape.circle,
          boxShadow: isPrimary ? AppTheme.cardShadow : [],
        ),
        child: Icon(
          icon,
          color: isPrimary ? Colors.white : AppTheme.textPrimary,
          size: isPrimary ? size * 0.5 : size * 0.45,
        ),
      ),
    );
  }
}
