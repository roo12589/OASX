import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/model/task_item_model.dart';
import 'package:oasx/views/common/app_widgets.dart';
import 'package:oasx/views/overview/overview_model.dart';
import 'package:oasx/views/overview/task_schedule_actions.dart';
import 'package:oasx/views/overview/task_time_quick_editor.dart';

/// 单条任务行：左侧时间 + 名称，右侧操作按钮
///
/// 交互：
/// - 点击行 → 打开任务详情
/// - 点击时间 → 快捷调整运行时间
/// - 行内按钮：立即运行 / 立即等待
/// - 右键 → 置底（一年后）
class TaskItemView extends StatelessWidget {
  const TaskItemView({
    super.key,
    required this.model,
    required this.state,
    this.onRunNow,
    this.onWaitNow,
    this.onBury,
    this.onSetNextRun,
    this.onOpenSetting,
  });

  final TaskItemModel model;
  final TaskRowState state;
  final VoidCallback? onRunNow;
  final VoidCallback? onWaitNow;
  final VoidCallback? onBury;

  /// 用户在快捷面板里选定了具体时间
  final void Function(DateTime target)? onSetNextRun;
  final VoidCallback? onOpenSetting;

  @override
  Widget build(BuildContext context) {
    if (model.isAllEmpty()) return const SizedBox.shrink();
    return _TaskRowBody(
      model: model,
      state: state,
      onRunNow: onRunNow,
      onWaitNow: onWaitNow,
      onBury: onBury,
      onSetNextRun: onSetNextRun,
      onOpenSetting: onOpenSetting,
    );
  }
}

class _TaskRowBody extends StatefulWidget {
  const _TaskRowBody({
    required this.model,
    required this.state,
    this.onRunNow,
    this.onWaitNow,
    this.onBury,
    this.onSetNextRun,
    this.onOpenSetting,
  });

  final TaskItemModel model;
  final TaskRowState state;
  final VoidCallback? onRunNow;
  final VoidCallback? onWaitNow;
  final VoidCallback? onBury;
  final void Function(DateTime target)? onSetNextRun;
  final VoidCallback? onOpenSetting;

  @override
  State<_TaskRowBody> createState() => _TaskRowBodyState();
}

class _TaskRowBodyState extends State<_TaskRowBody> {
  bool _hover = false;
  bool _menuOpen = false;

  bool get _isOverdue {
    final dt = widget.model.nextRunDateTime;
    if (dt == null) return false;
    return dt.isBefore(DateTime.now());
  }

  bool get _isBuried => isBuriedRunTime(widget.model.nextRunDateTime);

  @override
  Widget build(BuildContext context) {
    final running = widget.state == TaskRowState.running;
    final buried = _isBuried && !running;
    final overdue = !running && !buried && _isOverdue;
    final showActions = _hover || running || _menuOpen;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onOpenSetting,
        onSecondaryTapDown: (details) =>
            _showContextMenu(context, details.globalPosition),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          height: 46,
          padding: const EdgeInsets.only(left: 10, right: 8),
          decoration: BoxDecoration(
            color: running
                ? AppColors.accentDark
                : (_hover ? AppColors.panelSoft : Colors.transparent),
            border: Border(
              left: BorderSide(
                width: 2,
                color: running ? AppColors.accent : Colors.transparent,
              ),
            ),
          ),
          child: Row(
            children: [
              _TimeCell(
                time: widget.model.timeLabel,
                secondaryLabel: _secondaryLabel,
                running: running,
                overdue: overdue,
                buried: buried,
                onTap: widget.onSetNextRun == null
                    ? null
                    : () => _openTimeEditor(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.model.taskName.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                        height: 1.25,
                        fontWeight: running ? FontWeight.w600 : FontWeight.w500,
                        color: buried
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (_statusLabel != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        _statusLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          height: 1.15,
                          color:
                              running ? AppColors.accent : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              _RowActions(
                highlighted: showActions,
                onRunNow: widget.onRunNow,
                onWaitNow: widget.onWaitNow,
                onOpenSetting: widget.onOpenSetting,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 时间下方的日期 / 相对信息
  String? get _secondaryLabel {
    final date = widget.model.dateLabel;
    if (date != null) return date;
    return widget.model.nextRunDateTime == null ? null : I18n.today.tr;
  }

  /// 任务名下方的一行状态说明
  String? get _statusLabel {
    if (widget.state == TaskRowState.running) return I18n.running.tr;
    if (_isBuried) return I18n.buried.tr;
    return null;
  }

  Future<void> _openTimeEditor(BuildContext context) async {
    final setter = widget.onSetNextRun;
    if (setter == null) return;
    await TaskTimeQuickEditor.show(
      context: context,
      taskName: widget.model.taskName,
      currentNextRun: widget.model.nextRunDateTime,
      onApply: setter,
    );
  }

  Future<void> _showContextMenu(BuildContext context, Offset position) async {
    setState(() => _menuOpen = true);
    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
          position.dx, position.dy, position.dx + 4, position.dy + 4),
      color: AppColors.panelHi,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: AppColors.border),
      ),
      items: [
        PopupMenuItem<String>(
          value: 'run',
          height: 34,
          child: _menuRow(Icons.bolt_rounded, I18n.run_now.tr),
        ),
        PopupMenuItem<String>(
          value: 'wait',
          height: 34,
          child: _menuRow(Icons.pause_circle_outline_rounded, I18n.wait_now.tr),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'bury',
          height: 34,
          child: _menuRow(
              Icons.vertical_align_bottom_rounded, I18n.bury_one_year.tr),
        ),
        PopupMenuItem<String>(
          value: 'time',
          height: 34,
          child: _menuRow(Icons.schedule_rounded, I18n.adjust_run_time.tr),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'detail',
          height: 34,
          child: _menuRow(Icons.tune_rounded, I18n.task_setting.tr),
        ),
      ],
    );
    if (!mounted) return;
    setState(() => _menuOpen = false);
    switch (result) {
      case 'run':
        widget.onRunNow?.call();
      case 'wait':
        widget.onWaitNow?.call();
      case 'bury':
        widget.onBury?.call();
      case 'time':
        if (context.mounted) await _openTimeEditor(context);
      case 'detail':
        widget.onOpenSetting?.call();
    }
  }

  Widget _menuRow(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(label, style: AppText.body),
      ],
    );
  }
}

/// 左侧时间区：主值 + 日期 caption，点击打开快捷时间调整
class _TimeCell extends StatefulWidget {
  const _TimeCell({
    required this.time,
    required this.running,
    required this.overdue,
    required this.buried,
    this.secondaryLabel,
    this.onTap,
  });

  final String time;
  final String? secondaryLabel;
  final bool running;
  final bool overdue;
  final bool buried;
  final VoidCallback? onTap;

  @override
  State<_TimeCell> createState() => _TimeCellState();
}

class _TimeCellState extends State<_TimeCell> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final Color timeColor;
    if (widget.running) {
      timeColor = AppColors.accent;
    } else if (widget.overdue) {
      timeColor = AppColors.danger;
    } else if (widget.buried) {
      timeColor = AppColors.textMuted;
    } else {
      timeColor = _hover ? AppColors.accent : AppColors.textSecondary;
    }

    final Color secondaryColor;
    if (widget.running) {
      secondaryColor = AppColors.accent;
    } else if (widget.overdue) {
      secondaryColor = AppColors.danger;
    } else {
      secondaryColor = AppColors.textMuted;
    }

    final content = SizedBox(
      width: 62,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.time,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.mono.copyWith(
              height: 1.15,
              fontWeight: FontWeight.w600,
              color: timeColor,
            ),
          ),
          if (widget.secondaryLabel != null) ...[
            const SizedBox(height: 1),
            Text(
              widget.secondaryLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                height: 1.1,
                color: secondaryColor,
              ),
            ),
          ],
        ],
      ),
    );

    if (widget.onTap == null) return content;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        // 只响应时间区自身，不触发整行的“打开详情”
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Tooltip(
          message: I18n.adjust_run_time.tr,
          child: content,
        ),
      ),
    );
  }
}

class _RowActions extends StatelessWidget {
  const _RowActions({
    required this.highlighted,
    this.onRunNow,
    this.onWaitNow,
    this.onOpenSetting,
  });

  /// 悬停或运行中显示；隐藏时仍保留点击命中区域
  final bool highlighted;
  final VoidCallback? onRunNow;
  final VoidCallback? onWaitNow;
  final VoidCallback? onOpenSetting;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 120),
      opacity: highlighted ? 1 : 0,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: const Icon(Icons.bolt_rounded, size: 14),
            size: 24,
            tooltip: I18n.run_now.tr,
            onPressed: onRunNow,
          ),
          const SizedBox(width: 2),
          AppIconButton(
            icon: const Icon(Icons.pause_circle_outline_rounded, size: 14),
            size: 24,
            tooltip: I18n.wait_now.tr,
            onPressed: onWaitNow,
          ),
          const SizedBox(width: 2),
          AppIconButton(
            icon: const Icon(Icons.tune_rounded, size: 14),
            size: 24,
            tooltip: I18n.task_setting.tr,
            onPressed: onOpenSetting,
          ),
        ],
      ),
    );
  }
}
