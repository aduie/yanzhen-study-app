// ============================================================
// FlashCardScreen - 闪卡背诵页
// 核心特性：
//   1. 3D 翻转动画（Compose animateFloatAsState 对应 Flutter AnimationController）
//   2. 左右滑动切换（PageView）
//   3. 标记已掌握
//
// 对应 Android Compose：
//   @Composable
//   fun FlashCardScreen() {
//       var rotation by remember { mutableStateOf(0f) }
//       val rotationY by animateFloatAsState(rotation)
//       Box(modifier = Modifier.graphicsLayer { rotationY = ... }) { ... }
//   }
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/study_view_model.dart';
import '../../data/model/flash_card.dart';
import '../theme/app_theme.dart';
import '../components/common_widgets.dart';

/// 闪卡学习主界面
class FlashCardScreen extends StatefulWidget {
  const FlashCardScreen({super.key});

  @override
  State<FlashCardScreen> createState() => _FlashCardScreenState();
}

class _FlashCardScreenState extends State<FlashCardScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StudyViewModel>(
      builder: (context, vm, _) {
        final cards = vm.flashCards;

        return Scaffold(
          backgroundColor: AppTheme.backgroundGray,
          appBar: _buildAppBar(context, vm, cards),
          body: cards.isEmpty
              ? _buildEmptyState(context, vm)
              : _buildCardView(context, vm, cards),
        );
      },
    );
  }

  // ─── AppBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    StudyViewModel vm,
    List<FlashCard> cards,
  ) {
    final mastered = cards.where((c) => c.mastered).length;
    return AppBar(
      title: const Text('闪卡复习'),
      actions: [
        if (cards.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spacing16),
            child: Center(
              child: Text(
                '$mastered / ${cards.length} 已掌握',
                style: const TextStyle(
                  fontSize: AppTheme.fontS,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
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
      icon: Icons.style_rounded,
      title: '还没有闪卡',
      subtitle: '从首页导入学习资料后，系统会自动生成闪卡',
      action: ElevatedButton.icon(
        onPressed: () => vm.importDemoData(),
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('导入演示数据'),
      ),
    );
  }

  // ─── 卡片主视图 ───────────────────────────────────────────
  Widget _buildCardView(
    BuildContext context,
    StudyViewModel vm,
    List<FlashCard> cards,
  ) {
    return Column(
      children: [
        // 进度条
        _buildProgressBar(cards),

        // 文件选择器（如果有多个文件）
        if (vm.studyFiles.length > 1)
          _buildFileSelector(context, vm),

        // 卡片区域（PageView 横滑）
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: cards.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
              vm.jumpToCard(index);
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing20,
                  vertical: AppTheme.spacing16,
                ),
                child: _FlipCard(
                  card: cards[index],
                  onMasteredToggle: () => vm.toggleCardMastered(cards[index].id),
                ),
              );
            },
          ),
        ),

        // 底部导航
        _buildBottomNav(cards),

        const SizedBox(height: AppTheme.spacing16),
      ],
    );
  }

  // ─── 进度条 ────────────────────────────────────────────────
  Widget _buildProgressBar(List<FlashCard> cards) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacing16, AppTheme.spacing8,
        AppTheme.spacing16, 0,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_currentIndex + 1} / ${cards.length}',
                style: const TextStyle(
                  fontSize: AppTheme.fontS,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '${(((_currentIndex + 1) / cards.length) * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: AppTheme.fontS,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / cards.length,
              backgroundColor: AppTheme.surfaceBorder,
              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryBlue),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }

  // ─── 文件选择器 ───────────────────────────────────────────
  Widget _buildFileSelector(BuildContext context, StudyViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing16,
        vertical: AppTheme.spacing8,
      ),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: vm.studyFiles.length,
          separatorBuilder: (_, __) => const SizedBox(width: AppTheme.spacing8),
          itemBuilder: (context, index) {
            final file = vm.studyFiles[index];
            final isSelected = vm.selectedFile?.id == file.id;
            return GestureDetector(
              onTap: () {
                vm.selectFile(file);
                setState(() => _currentIndex = 0);
                _pageController.jumpToPage(0);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing12,
                  vertical: AppTheme.spacing8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryBlue
                      : AppTheme.backgroundGray,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryBlue
                        : AppTheme.surfaceBorder,
                  ),
                ),
                child: Text(
                  file.name,
                  style: TextStyle(
                    fontSize: AppTheme.fontS,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── 底部导航控制 ─────────────────────────────────────────
  Widget _buildBottomNav(List<FlashCard> cards) {
    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex == cards.length - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: isFirst
                ? null
                : () => _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    ),
            icon: const Icon(Icons.arrow_back_ios_rounded),
            color: isFirst ? AppTheme.textDisabled : AppTheme.textPrimary,
            style: IconButton.styleFrom(
              backgroundColor: isFirst ? AppTheme.backgroundGray : AppTheme.surfaceCard,
              padding: const EdgeInsets.all(AppTheme.spacing12),
            ),
          ),

          // 点击指示器
          Row(
            children: List.generate(
              cards.length.clamp(0, 7),
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _currentIndex ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _currentIndex
                      ? AppTheme.primaryBlue
                      : AppTheme.surfaceBorder,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
              ),
            ),
          ),

          IconButton(
            onPressed: isLast
                ? null
                : () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    ),
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            color: isLast ? AppTheme.textDisabled : AppTheme.textPrimary,
            style: IconButton.styleFrom(
              backgroundColor: isLast ? AppTheme.backgroundGray : AppTheme.surfaceCard,
              padding: const EdgeInsets.all(AppTheme.spacing12),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 翻转卡片组件 ─────────────────────────────────────────────
/// 3D 翻转闪卡
/// 对应 Android Compose 的 graphicsLayer + rotationY 动画
class _FlipCard extends StatefulWidget {
  final FlashCard card;
  final VoidCallback onMasteredToggle;

  const _FlipCard({
    required this.card,
    required this.onMasteredToggle,
  });

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    // AnimationController 对应 Android 的 ValueAnimator
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    // Tween 对应 Android 的 ofFloat(0, 180)
    _animation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: pi / 2)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -pi / 2, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_controller.isAnimating) return;

    if (_showFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }

    // 在动画中途切换内容
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() => _showFront = !_showFront);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 翻转提示
        AnimatedOpacity(
          opacity: _showFront ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing12, vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app_rounded,
                    size: 14, color: AppTheme.primaryBlue),
                SizedBox(width: 4),
                Text(
                  '点击卡片查看答案',
                  style: TextStyle(
                    fontSize: AppTheme.fontXS,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppTheme.spacing12),

        // 3D 翻转卡片
        Expanded(
          child: GestureDetector(
            onTap: _flip,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform(
                  // 绕 Y 轴旋转（3D 翻转效果）
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001) // 透视
                    ..rotateY(_animation.value),
                  alignment: Alignment.center,
                  child: _showFront
                      ? _buildCardFace(
                          context: context,
                          content: widget.card.front,
                          isFront: true,
                          isMastered: widget.card.mastered,
                        )
                      : _buildCardFace(
                          context: context,
                          content: widget.card.back,
                          isFront: false,
                          isMastered: widget.card.mastered,
                        ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: AppTheme.spacing16),

        // 操作按钮行
        _buildActionRow(),
      ],
    );
  }

  // ─── 卡片正/背面 ──────────────────────────────────────────
  Widget _buildCardFace({
    required BuildContext context,
    required String content,
    required bool isFront,
    required bool isMastered,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isMastered
            ? const Color(0xFFF0FDF4)  // 已掌握：淡绿色
            : AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(
          color: isMastered
              ? AppTheme.accentGreen.withValues(alpha: 0.3)
              : AppTheme.surfaceBorder,
          width: isMastered ? 2 : 1,
        ),
        boxShadow: AppTheme.strongShadow,
      ),
      child: Stack(
        children: [
          // 背景装饰
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFront
                    ? AppTheme.primaryBlue.withValues(alpha: 0.04)
                    : AppTheme.secondaryPurple.withValues(alpha: 0.04),
              ),
            ),
          ),

          // 内容
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 标签
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacing8,
                        vertical: AppTheme.spacing4,
                      ),
                      decoration: BoxDecoration(
                        color: isFront
                            ? AppTheme.primaryBlue.withValues(alpha: 0.1)
                            : AppTheme.secondaryPurple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isFront ? Icons.help_outline_rounded : Icons.lightbulb_rounded,
                            size: 12,
                            color: isFront ? AppTheme.primaryBlue : AppTheme.secondaryPurple,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isFront ? '题目' : '答案',
                            style: TextStyle(
                              fontSize: AppTheme.fontXS,
                              fontWeight: FontWeight.w600,
                              color: isFront ? AppTheme.primaryBlue : AppTheme.secondaryPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isMastered) ...[
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacing8, vertical: AppTheme.spacing4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 12, color: AppTheme.accentGreen),
                            SizedBox(width: 4),
                            Text(
                              '已掌握',
                              style: TextStyle(
                                fontSize: AppTheme.fontXS,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.accentGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: AppTheme.spacing20),

                // 主要内容
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      content,
                      style: TextStyle(
                        fontSize: isFront ? AppTheme.fontL : AppTheme.fontM,
                        fontWeight: isFront ? FontWeight.w600 : FontWeight.w400,
                        color: AppTheme.textPrimary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),

                // 翻转提示（背面）
                if (!isFront) ...[
                  const SizedBox(height: AppTheme.spacing12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.touch_app_rounded,
                          size: 14, color: AppTheme.textHint),
                      SizedBox(width: 4),
                      Text(
                        '再次点击返回题目',
                        style: TextStyle(
                          fontSize: AppTheme.fontXS,
                          color: AppTheme.textHint,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── 底部操作按钮 ─────────────────────────────────────────
  Widget _buildActionRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 翻转按钮
        OutlinedButton.icon(
          onPressed: _flip,
          icon: const Icon(Icons.flip_rounded, size: 18),
          label: const Text('翻转'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing20, vertical: AppTheme.spacing12,
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spacing16),
        // 掌握按钮
        ElevatedButton.icon(
          onPressed: widget.onMasteredToggle,
          icon: Icon(
            widget.card.mastered
                ? Icons.check_circle_rounded
                : Icons.check_circle_outline_rounded,
            size: 18,
          ),
          label: Text(widget.card.mastered ? '取消掌握' : '已掌握'),
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.card.mastered
                ? AppTheme.accentGreen
                : AppTheme.primaryBlue,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing20, vertical: AppTheme.spacing12,
            ),
          ),
        ),
      ],
    );
  }
}
