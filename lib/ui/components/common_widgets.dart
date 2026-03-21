// ============================================================
// 公共 UI 组件库
// ============================================================

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../../data/model/study_file.dart';

// ─── 1. 文件类型标签 ────────────────────────────────────────
class FileTypeBadge extends StatelessWidget {
  final FileType type;

  const FileTypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    IconData icon;

    switch (type) {
      case FileType.pdf:
        bg = AppTheme.tagPdf;
        textColor = AppTheme.tagPdfText;
        icon = Icons.picture_as_pdf_rounded;
        break;
      case FileType.image:
        bg = AppTheme.tagImage;
        textColor = AppTheme.tagImageText;
        icon = Icons.image_rounded;
        break;
      case FileType.text:
        bg = AppTheme.tagText;
        textColor = AppTheme.tagTextText;
        icon = Icons.description_rounded;
        break;
      case FileType.unknown:
        bg = AppTheme.backgroundGray;
        textColor = AppTheme.textSecondary;
        icon = Icons.insert_drive_file_rounded;
        break;
    }

    final label = switch (type) {
      FileType.pdf => 'PDF',
      FileType.image => '图片',
      FileType.text => '文本',
      FileType.unknown => '文件',
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing8,
        vertical: AppTheme.spacing4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: AppTheme.fontXS,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 2. 进度圆环 ──────────────────────────────────────────
class CircularProgress extends StatelessWidget {
  final double value;
  final double size;
  final Color color;
  final String label;

  const CircularProgress({
    super.key,
    required this.value,
    this.size = 60,
    this.color = AppTheme.primaryBlue,
    this.label = '',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value,
            backgroundColor: AppTheme.surfaceBorder,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            strokeWidth: 4,
            strokeCap: StrokeCap.round,
          ),
          Text(
            label.isEmpty ? '${(value * 100).toInt()}%' : label,
            style: TextStyle(
              fontSize: size * 0.22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 3. 空状态组件 ───────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.backgroundGray,
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              ),
              child: Icon(icon, size: 40, color: AppTheme.textHint),
            ),
            const SizedBox(height: AppTheme.spacing16),
            Text(
              title,
              style: const TextStyle(
                fontSize: AppTheme.fontL,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spacing8),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: AppTheme.fontM,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppTheme.spacing24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

// ─── 4. 统计卡片 ─────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.color = AppTheme.primaryBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: AppTheme.spacing12),
          Text(
            value,
            style: const TextStyle(
              fontSize: AppTheme.fontXL,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacing4),
          Text(
            label,
            style: const TextStyle(
              fontSize: AppTheme.fontS,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 5. 加载叠层 ─────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  final String message;

  const LoadingOverlay({super.key, this.message = '正在处理...'});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.4),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(AppTheme.spacing24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
            boxShadow: AppTheme.strongShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation(AppTheme.primaryBlue),
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),
              Text(
                message,
                style: const TextStyle(
                  fontSize: AppTheme.fontM,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── 6. 简洁分割线 ───────────────────────────────────────
class AppDivider extends StatelessWidget {
  final double indent;

  const AppDivider({super.key, this.indent = 0});

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: AppTheme.surfaceBorder,
      thickness: 1,
      height: 1,
      indent: indent,
    );
  }
}

// ─── 7. 标签栏项目 ───────────────────────────────────────
class TagChip extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? textColor;

  const TagChip({
    super.key,
    required this.label,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color ?? AppTheme.backgroundGray,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppTheme.fontXS,
          fontWeight: FontWeight.w500,
          color: textColor ?? AppTheme.textSecondary,
        ),
      ),
    );
  }
}
