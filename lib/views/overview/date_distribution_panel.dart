import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/views/common/app_widgets.dart';
import 'package:oasx/views/overview/overview_model.dart';

/// 面板头统一高度
const double _kPanelHeaderHeight = 44;

/// 日期分布面板：今天 + 未来 7 天
///
/// 7 天横向扁平条，今天用主色浅容器 + 主色数字 + 细边框标识。
/// 窗口较窄时自动压缩单元格（缩小字号、用单字星期），避免文字被裁掉。
class DateDistributionPanel extends StatelessWidget {
  const DateDistributionPanel({
    super.key,
    required this.buckets,
    required this.totalCount,
    this.farthestLabel,
  });

  final List<DateBucket> buckets;
  final int totalCount;

  /// 窗口外最远任务的日期提示（没有则隐藏）
  final String? farthestLabel;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      I18n.next_7_days.tr,
      '${I18n.total.tr} $totalCount ${I18n.items.tr}',
      if (farthestLabel != null) farthestLabel!,
    ].join(' · ');

    return AppPanel(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _kPanelHeaderHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Text(
                    I18n.task_date_distribution.tr,
                    style: AppText.sectionTitle,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const AppDivider(),
          Padding(
            padding: const EdgeInsets.all(10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = 4.0;
                final count = buckets.length;
                final cellWidth =
                    (constraints.maxWidth - gap * (count - 1)) / count;
                // 单元格过窄时降到紧凑模式：单字星期 + 更小字号
                final compact = cellWidth < 34;
                return Row(
                  children: [
                    for (int i = 0; i < count; i++) ...[
                      if (i > 0) const SizedBox(width: gap),
                      Expanded(
                        child: _DateCell(
                          bucket: buckets[i],
                          compact: compact,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DateCell extends StatefulWidget {
  const _DateCell({required this.bucket, this.compact = false});

  final DateBucket bucket;
  final bool compact;

  @override
  State<_DateCell> createState() => _DateCellState();
}

class _DateCellState extends State<_DateCell> {
  bool _hover = false;

  DateBucket get bucket => widget.bucket;

  /// 紧凑模式下「周二」→「二」，「今天」保留
  String get _label {
    final label = bucket.label;
    if (!widget.compact) return label;
    if (bucket.isToday) return label;
    if (label.isEmpty) return label;
    // 去掉开头的「周」
    return label.length > 1 && label.startsWith('周')
        ? label.substring(1)
        : label;
  }

  @override
  Widget build(BuildContext context) {
    final isToday = bucket.isToday;
    final background = isToday
        ? AppColors.accentDark
        : (_hover ? AppColors.panelHover : Colors.transparent);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 54,
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 2 : 4,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(
            color: isToday
                ? AppColors.accent.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // FittedBox 保证再窄也不会裁掉文字
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: widget.compact ? 9 : 10,
                  height: 1.2,
                  fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                  color: isToday ? AppColors.accent : AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${bucket.count}',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: widget.compact ? 14 : 16,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: isToday ? AppColors.accent : AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (bucket.count > 0) ...[
              const SizedBox(height: 3),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isToday ? AppColors.accent : AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
