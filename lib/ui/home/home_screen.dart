// ============================================================
// HomeScreen - 首页
// 对应 Android Compose：
//   @Composable
//   fun HomeScreen(viewModel: StudyViewModel = hiltViewModel()) {
//       val studyFiles by viewModel.studyFiles.collectAsStateWithLifecycle()
//       ...
//   }
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/study_view_model.dart';
import '../../data/model/study_file.dart';
import '../components/common_widgets.dart';
import '../theme/app_theme.dart';
import 'import_dialog.dart';

/// 首页主界面
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StudyViewModel>(
      builder: (context, vm, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundGray,
          appBar: _buildAppBar(context, vm),
          body: Stack(
            children: [
              _buildBody(context, vm),
              // 加载叠层
              if (vm.isLoading)
                LoadingOverlay(
                  message: vm.importState == ImportState.parsing
                      ? '正在解析内容，智能提取题目...'
                      : '正在导入文件...',
                ),
            ],
          ),
          floatingActionButton: _buildFAB(context, vm),
        );
      },
    );
  }

  // ─── AppBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context, StudyViewModel vm) {
    return AppBar(
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: AppTheme.spacing8),
          const Text(
            '研真',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: () {}, // TODO: 搜索功能
          tooltip: '搜索',
        ),
        const SizedBox(width: AppTheme.spacing8),
      ],
    );
  }

  // ─── 主体内容 ─────────────────────────────────────────────
  Widget _buildBody(BuildContext context, StudyViewModel vm) {
    return CustomScrollView(
      slivers: [
        // 统计概览
        SliverToBoxAdapter(child: _buildStats(vm)),

        // 导入区域
        SliverToBoxAdapter(child: _buildImportSection(context, vm)),

        // 最近学习标题
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacing16, AppTheme.spacing8,
              AppTheme.spacing16, AppTheme.spacing12,
            ),
            child: Row(
              children: [
                const Text(
                  '我的资料',
                  style: TextStyle(
                    fontSize: AppTheme.fontL,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: AppTheme.spacing8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacing8, vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    '${vm.studyFiles.length}',
                    style: const TextStyle(
                      fontSize: AppTheme.fontXS,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 文件列表
        vm.studyFiles.isEmpty
            ? SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.folder_open_rounded,
                  title: '还没有学习资料',
                  subtitle: '点击下方按钮导入题目或体验演示数据',
                  action: ElevatedButton.icon(
                    onPressed: () => vm.importDemoData(),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('体验演示数据'),
                  ),
                ),
              )
            : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildFileCard(
                    context,
                    vm.studyFiles[index],
                    vm,
                  ),
                  childCount: vm.studyFiles.length,
                ),
              ),

        // 底部间距
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  // ─── 统计概览卡片 ─────────────────────────────────────────
  Widget _buildStats(StudyViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacing16, AppTheme.spacing16,
        AppTheme.spacing16, 0,
      ),
      child: Row(
        children: [
          Expanded(
            child: StatCard(
              value: '${vm.totalQuestions}',
              label: '题目总数',
              icon: Icons.quiz_rounded,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(width: AppTheme.spacing12),
          Expanded(
            child: StatCard(
              value: '${vm.masteredCards}',
              label: '已掌握',
              icon: Icons.check_circle_rounded,
              color: AppTheme.accentGreen,
            ),
          ),
          const SizedBox(width: AppTheme.spacing12),
          Expanded(
            child: StatCard(
              value: vm.totalCards > 0
                  ? '${(vm.masteryRate * 100).toInt()}%'
                  : '--',
              label: '掌握率',
              icon: Icons.trending_up_rounded,
              color: AppTheme.accentOrange,
            ),
          ),
        ],
      ),
    );
  }

  // ─── 导入区域 ─────────────────────────────────────────────
  Widget _buildImportSection(BuildContext context, StudyViewModel vm) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      child: InkWell(
        onTap: () => _showImportDialog(context, vm),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacing20),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
            border: Border.all(
              color: AppTheme.primaryBlue.withValues(alpha: 0.2),
              width: 1.5,
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: AppTheme.spacing16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '导入学习资料',
                      style: TextStyle(
                        fontSize: AppTheme.fontM,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '支持 PDF / 图片 / 文本，自动提取题目',
                      style: TextStyle(
                        fontSize: AppTheme.fontS,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppTheme.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── 文件卡片 ─────────────────────────────────────────────
  Widget _buildFileCard(
    BuildContext context,
    StudyFile file,
    StudyViewModel vm,
  ) {
    final progress = file.questionCount > 0
        ? vm.getCardsForFile(file.id).where((c) => c.mastered).length /
          file.questionCount
        : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing16,
        vertical: 6,
      ),
      child: InkWell(
        onTap: () {
          vm.selectFile(file);
          // 导航到对应功能由父 Widget (MainApp) 处理
          DefaultTabController.of(context); // 触发 tab 切换通过回调
          final tabNotifier = context
              .findAncestorWidgetOfExactType<MainTabController>();
          tabNotifier?.onFileTapped(context, file, vm);
        },
        onLongPress: () => _showDeleteDialog(context, file, vm),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        child: Container(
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
                  Expanded(
                    child: Text(
                      file.name,
                      style: const TextStyle(
                        fontSize: AppTheme.fontM,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing8),
                  FileTypeBadge(type: file.type),
                ],
              ),
              const SizedBox(height: AppTheme.spacing8),
              Row(
                children: [
                  Icon(
                    Icons.quiz_outlined,
                    size: 14,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${file.questionCount} 道题',
                    style: const TextStyle(
                      fontSize: AppTheme.fontS,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(file.lastStudiedAt),
                    style: const TextStyle(
                      fontSize: AppTheme.fontXS,
                      color: AppTheme.textHint,
                    ),
                  ),
                ],
              ),
              if (file.questionCount > 0) ...[
                const SizedBox(height: AppTheme.spacing12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: AppTheme.surfaceBorder,
                          valueColor: const AlwaysStoppedAnimation(
                            AppTheme.accentGreen,
                          ),
                          minHeight: 4,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing8),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: AppTheme.fontXS,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accentGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ─── FAB 按钮 ─────────────────────────────────────────────
  Widget _buildFAB(BuildContext context, StudyViewModel vm) {
    return FloatingActionButton.extended(
      onPressed: () => _showImportDialog(context, vm),
      backgroundColor: AppTheme.primaryBlue,
      icon: const Icon(Icons.add_rounded, color: Colors.white),
      label: const Text(
        '导入资料',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      elevation: 2,
    );
  }

  // ─── 显示导入对话框 ───────────────────────────────────────
  void _showImportDialog(BuildContext context, StudyViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ImportBottomSheet(viewModel: vm),
    );
  }

  // ─── 删除确认对话框 ───────────────────────────────────────
  void _showDeleteDialog(BuildContext context, StudyFile file, StudyViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除资料'),
        content: Text('确定要删除「${file.name}」吗？\n相关题目和闪卡也会一并删除。'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              vm.deleteFile(file.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentRed,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return '今天';
    if (diff.inDays == 1) return '昨天';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${date.month}/${date.day}';
  }
}

// ─── MainTabController（跨页面通信）────────────────────────────
class MainTabController extends InheritedWidget {
  final void Function(BuildContext, StudyFile, StudyViewModel) onFileTapped;

  const MainTabController({
    super.key,
    required this.onFileTapped,
    required super.child,
  });

  static MainTabController? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainTabController>();
  }

  @override
  bool updateShouldNotify(MainTabController oldWidget) => false;
}
