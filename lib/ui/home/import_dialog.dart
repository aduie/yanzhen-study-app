// ============================================================
// ImportBottomSheet - 导入资料底部弹窗
// 支持：文本粘贴、演示数据、文件选择
// ============================================================

import 'package:flutter/material.dart';
import '../../viewmodel/study_view_model.dart';
import '../theme/app_theme.dart';

class ImportBottomSheet extends StatefulWidget {
  final StudyViewModel viewModel;

  const ImportBottomSheet({super.key, required this.viewModel});

  @override
  State<ImportBottomSheet> createState() => _ImportBottomSheetState();
}

class _ImportBottomSheetState extends State<ImportBottomSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  bool _showTextInput = false;

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXL),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 拖动条
              Container(
                margin: const EdgeInsets.only(top: AppTheme.spacing12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textDisabled,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppTheme.spacing20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '导入学习资料',
                      style: TextStyle(
                        fontSize: AppTheme.fontXL,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '选择导入方式',
                      style: TextStyle(
                        fontSize: AppTheme.fontS,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing20),

                    // 导入方式选项
                    if (!_showTextInput) ...[
                      _buildOptionTile(
                        icon: Icons.text_snippet_rounded,
                        color: AppTheme.primaryBlue,
                        title: '粘贴文本',
                        subtitle: '将题目文本粘贴到输入框，自动识别结构',
                        onTap: () => setState(() => _showTextInput = true),
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      _buildOptionTile(
                        icon: Icons.play_circle_rounded,
                        color: AppTheme.accentGreen,
                        title: '体验演示数据',
                        subtitle: '使用内置的计算机基础真题示例',
                        onTap: () {
                          Navigator.pop(context);
                          widget.viewModel.importDemoData();
                        },
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      _buildOptionTile(
                        icon: Icons.picture_as_pdf_rounded,
                        color: AppTheme.accentOrange,
                        title: 'PDF / 图片 / 文档',
                        subtitle: 'Android 版支持文件选择和 OCR',
                        onTap: () => _showFilePicker(context),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacing8, vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentOrange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: const Text(
                            'Android',
                            style: TextStyle(
                              fontSize: AppTheme.fontXS,
                              color: AppTheme.accentOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      // 文本输入区
                      _buildTextInputArea(),
                    ],

                    const SizedBox(height: AppTheme.spacing8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusL),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        decoration: BoxDecoration(
          color: AppTheme.backgroundGray,
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
          border: Border.all(color: AppTheme.surfaceBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: AppTheme.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: AppTheme.fontM,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: AppTheme.spacing8),
                        trailing,
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: AppTheme.fontS,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textHint,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextInputArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 返回按钮
        GestureDetector(
          onTap: () => setState(() => _showTextInput = false),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back_ios_rounded, size: 14, color: AppTheme.textSecondary),
              Text(
                '返回',
                style: TextStyle(
                  fontSize: AppTheme.fontS,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacing12),

        // 名称输入
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            hintText: '资料名称（可选）',
            prefixIcon: Icon(Icons.label_outline_rounded),
          ),
        ),
        const SizedBox(height: AppTheme.spacing12),

        // 文本输入
        TextField(
          controller: _textController,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: '将题目内容粘贴到这里...\n\n支持格式：\n【题目】... 【答案】... 【解析】...\n或 Q: ... A: ...\n或普通段落文本',
            alignLabelWithHint: true,
            contentPadding: EdgeInsets.all(AppTheme.spacing16),
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),

        // 提交按钮
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              final text = _textController.text.trim();
              if (text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请先输入题目内容')),
                );
                return;
              }
              Navigator.pop(context);
              widget.viewModel.importFromText(
                text,
                _nameController.text.trim(),
              );
            },
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text('智能解析并导入'),
          ),
        ),

        // 格式提示
        const SizedBox(height: AppTheme.spacing12),
        Container(
          padding: const EdgeInsets.all(AppTheme.spacing12),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.lightbulb_outline_rounded,
                      size: 14, color: AppTheme.primaryBlue),
                  SizedBox(width: 4),
                  Text(
                    '推荐格式',
                    style: TextStyle(
                      fontSize: AppTheme.fontS,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Text(
                '【题目】TCP 和 UDP 的区别？\n【答案】TCP 面向连接，UDP 无连接\n【解析】...',
                style: TextStyle(
                  fontSize: AppTheme.fontXS,
                  color: AppTheme.textSecondary,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showFilePicker(BuildContext context) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('文件选择功能在 Android 设备上可用'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
