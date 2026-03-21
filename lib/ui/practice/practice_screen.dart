// ============================================================
// PracticeScreen - 题目练习页
// 功能：
//   1. 题目列表展示
//   2. 点击题目展开答案和解析（Accordion 手风琴效果）
//   3. 搜索过滤
//
// 对应 Android Compose LazyColumn + AnimatedVisibility
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/study_view_model.dart';
import '../../data/model/question.dart';
import '../theme/app_theme.dart';
import '../components/common_widgets.dart';

/// 练习主界面
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _expandedIds = {}; // 展开的题目 ID 集合

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StudyViewModel>(
      builder: (context, vm, _) {
        final allQuestions = vm.questions;
        final filtered = _filterQuestions(allQuestions);

        return Scaffold(
          backgroundColor: AppTheme.backgroundGray,
          appBar: _buildAppBar(allQuestions.length),
          body: Column(
            children: [
              // 搜索栏
              _buildSearchBar(),

              // 过滤器栏
              if (vm.studyFiles.length > 1)
                _buildFileFilter(context, vm),

              // 题目列表
              Expanded(
                child: filtered.isEmpty
                    ? _buildEmptyState(vm)
                    : _buildQuestionList(filtered, vm),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── AppBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(int total) {
    return AppBar(
      title: const Text('题目练习'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppTheme.spacing16),
          child: Center(
            child: Text(
              '$total 道题',
              style: const TextStyle(
                fontSize: AppTheme.fontS,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── 搜索栏 ────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      color: AppTheme.backgroundWhite,
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacing16, AppTheme.spacing12,
        AppTheme.spacing16, AppTheme.spacing12,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
        decoration: InputDecoration(
          hintText: '搜索题目关键词...',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacing16, vertical: AppTheme.spacing12,
          ),
        ),
      ),
    );
  }

  // ─── 文件过滤器 ───────────────────────────────────────────
  Widget _buildFileFilter(BuildContext context, StudyViewModel vm) {
    return Container(
      height: 44,
      color: AppTheme.backgroundWhite,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
        itemCount: vm.studyFiles.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: AppTheme.spacing8),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final isSelected = isAll
              ? vm.selectedFile == null
              : vm.selectedFile?.id == vm.studyFiles[index - 1].id;

          return GestureDetector(
            onTap: () {
              if (!isAll) {
                vm.selectFile(vm.studyFiles[index - 1]);
              }
            },
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing12),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: Text(
                isAll ? '全部' : vm.studyFiles[index - 1].name,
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
    );
  }

  // ─── 空状态 ───────────────────────────────────────────────
  Widget _buildEmptyState(StudyViewModel vm) {
    if (_searchQuery.isNotEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: '没有找到相关题目',
        subtitle: '换个关键词试试',
      );
    }
    return EmptyState(
      icon: Icons.quiz_rounded,
      title: '还没有题目',
      subtitle: '从首页导入学习资料后，系统会自动解析题目',
      action: ElevatedButton(
        onPressed: () => vm.importDemoData(),
        child: const Text('体验演示数据'),
      ),
    );
  }

  // ─── 题目列表 ─────────────────────────────────────────────
  Widget _buildQuestionList(List<Question> questions, StudyViewModel vm) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing16,
        vertical: AppTheme.spacing12,
      ),
      itemCount: questions.length,
      itemBuilder: (context, index) {
        final question = questions[index];
        final isExpanded = _expandedIds.contains(question.id);

        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spacing8),
          child: _QuestionCard(
            question: question,
            index: index + 1,
            isExpanded: isExpanded,
            onToggle: () {
              setState(() {
                if (isExpanded) {
                  _expandedIds.remove(question.id);
                } else {
                  _expandedIds.add(question.id);
                }
              });
            },
          ),
        );
      },
    );
  }

  // ─── 过滤逻辑 ─────────────────────────────────────────────
  List<Question> _filterQuestions(List<Question> questions) {
    if (_searchQuery.isEmpty) return questions;
    return questions.where((q) =>
      q.questionText.toLowerCase().contains(_searchQuery) ||
      q.answer.toLowerCase().contains(_searchQuery) ||
      q.explanation.toLowerCase().contains(_searchQuery)
    ).toList();
  }
}

// ─── 题目卡片组件 ─────────────────────────────────────────────
class _QuestionCard extends StatelessWidget {
  final Question question;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _QuestionCard({
    required this.question,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        border: Border.all(
          color: isExpanded
              ? AppTheme.primaryBlue.withValues(alpha: 0.3)
              : AppTheme.surfaceBorder,
        ),
        boxShadow: isExpanded ? AppTheme.cardShadow : [],
      ),
      child: Column(
        children: [
          // 题目头部（点击展开/收起）
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 题号
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isExpanded
                          ? AppTheme.primaryBlue
                          : AppTheme.backgroundGray,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$index',
                        style: TextStyle(
                          fontSize: AppTheme.fontXS,
                          fontWeight: FontWeight.w700,
                          color: isExpanded
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing12),
                  // 题目文本
                  Expanded(
                    child: Text(
                      question.questionText,
                      style: const TextStyle(
                        fontSize: AppTheme.fontM,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacing8),
                  // 展开图标
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 答案和解析（展开部分）
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: isExpanded
                ? Container(
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundGray,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppTheme.radiusL),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppDivider(),
                        // 答案区域
                        if (question.answer.isNotEmpty)
                          _buildAnswerSection(
                            icon: Icons.check_rounded,
                            title: '答案',
                            content: question.answer,
                            titleColor: AppTheme.accentGreen,
                            bgColor: const Color(0xFFF0FDF4),
                          ),
                        // 解析区域
                        if (question.explanation.isNotEmpty &&
                            question.explanation != '暂无解析')
                          _buildAnswerSection(
                            icon: Icons.lightbulb_rounded,
                            title: '解析',
                            content: question.explanation,
                            titleColor: AppTheme.accentOrange,
                            bgColor: const Color(0xFFFFF8E6),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerSection({
    required IconData icon,
    required String title,
    required String content,
    required Color titleColor,
    required Color bgColor,
  }) {
    return Container(
      margin: const EdgeInsets.all(AppTheme.spacing12),
      padding: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: titleColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: titleColor),
              const SizedBox(width: AppTheme.spacing4),
              Text(
                title,
                style: TextStyle(
                  fontSize: AppTheme.fontS,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            content,
            style: const TextStyle(
              fontSize: AppTheme.fontM,
              color: AppTheme.textPrimary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
