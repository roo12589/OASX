import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/api/api_client.dart';
import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/model/task_stats_model.dart';
import 'package:oasx/views/common/app_widgets.dart';

/// 任务统计：按配置读取后端 SQLite 中持久化的任务运行记录。
class TaskStatsPane extends StatefulWidget {
  const TaskStatsPane({
    super.key,
    required this.scriptName,
    this.active = true,
  });

  final String scriptName;

  /// 仅当所在 Tab 被选中时才请求数据，避免隐藏页面产生无谓请求。
  final bool active;

  @override
  State<TaskStatsPane> createState() => _TaskStatsPaneState();
}

class _TaskStatsPaneState extends State<TaskStatsPane> {
  static const Duration _refreshInterval = Duration(seconds: 60);

  int _days = 7;
  bool _loading = true;
  String? _error;
  TaskStatsOverview? _overview;
  Timer? _timer;

  String? _expandedTask;
  final Map<String, List<TaskDailyStat>> _taskDaily = {};
  final Set<String> _loadingTasks = {};

  @override
  void initState() {
    super.initState();
    if (widget.active) {
      _activate();
    }
  }

  @override
  void didUpdateWidget(covariant TaskStatsPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scriptName != widget.scriptName) {
      _timer?.cancel();
      setState(() {
        _overview = null;
        _error = null;
        _loading = true;
        _expandedTask = null;
        _taskDaily.clear();
      });
      if (widget.active) {
        _load();
      }
      return;
    }
    if (widget.active && !oldWidget.active) {
      _activate();
    } else if (!widget.active && oldWidget.active) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _activate() {
    // 定时器在首次成功请求后启动，避免离线/测试环境留下空转计时器。
    _load();
  }

  void _ensureTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_refreshInterval, (_) => _load(silent: true));
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    Map<String, dynamic>? data;
    try {
      data = await ApiClient().getStatsOverview(widget.scriptName, days: _days);
    } catch (_) {
      data = null;
    }
    if (!mounted) return;
    if (data == null) {
      // 失败后停止轮询，避免离线时反复请求；用户可手动重试。
      _timer?.cancel();
      if (!silent) {
        setState(() {
          _loading = false;
          _error = I18n.network_error.tr;
        });
      }
      return;
    }
    final overview = TaskStatsOverview.fromJson(data);
    setState(() {
      _loading = false;
      _error = null;
      _overview = overview;
    });
    _ensureTimer();
  }

  void _changeDays(int days) {
    if (_days == days) return;
    setState(() {
      _days = days;
      _expandedTask = null;
      _taskDaily.clear();
    });
    _load();
  }

  Future<void> _toggleTask(String taskName) async {
    if (_expandedTask == taskName) {
      setState(() => _expandedTask = null);
      return;
    }
    setState(() => _expandedTask = taskName);
    if (_taskDaily.containsKey(taskName) || _loadingTasks.contains(taskName)) {
      return;
    }
    _loadingTasks.add(taskName);
    Map<String, dynamic>? data;
    try {
      data = await ApiClient()
          .getTaskDailyStats(widget.scriptName, taskName, days: _days);
    } catch (_) {
      data = null;
    }
    _loadingTasks.remove(taskName);
    if (!mounted) return;
    final daily = <TaskDailyStat>[];
    if (data != null) {
      final raw = data['daily'];
      if (raw is List) {
        for (final item in raw.whereType<Map>()) {
          daily.add(TaskDailyStat.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    setState(() => _taskDaily[taskName] = daily);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(),
        const AppDivider(),
        Expanded(child: _body()),
      ],
    );
  }

  Widget _toolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 6),
      child: Row(
        children: [
          _RangeChip(
            label: I18n.last_7_days.tr,
            selected: _days == 7,
            onTap: () => _changeDays(7),
          ),
          const SizedBox(width: 4),
          _RangeChip(
            label: I18n.last_30_days.tr,
            selected: _days == 30,
            onTap: () => _changeDays(30),
          ),
          const Spacer(),
          if (_overview != null) ...[
            Text(I18n.success_rate.tr, style: AppText.caption),
            const SizedBox(width: 4),
            Text(
              formatSuccessRate(_overview!.range.successRate),
              style: AppText.body.copyWith(
                fontWeight: FontWeight.w600,
                color: _overview!.range.failed > 0
                    ? AppColors.warning
                    : AppColors.accent,
              ),
            ),
            const SizedBox(width: 10),
          ],
          AppIconButton(
            icon: const Icon(Icons.refresh_rounded, size: 14),
            size: 26,
            tooltip: I18n.log_reload.tr,
            onPressed: _load,
          ),
        ],
      ),
    );
  }

  Widget _body() {
    final overview = _overview;
    if (overview == null) {
      if (_loading) {
        return Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accent,
            ),
          ),
        );
      }
      return TaskStatsEmptyState(
        message: _error ?? I18n.task_stats_empty.tr,
        onRetry: _load,
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _summaryTiles(overview),
          const SizedBox(height: 14),
          Text(I18n.daily_trend.tr, style: AppText.sectionTitle),
          const SizedBox(height: 8),
          _DailyBars(daily: overview.daily),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(I18n.task_stats_overview.tr, style: AppText.sectionTitle),
              const Spacer(),
              Text(
                '${I18n.records_total.tr}: ${overview.range.runs}',
                style: AppText.caption,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (overview.tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(I18n.task_stats_empty.tr, style: AppText.caption),
              ),
            )
          else
            ...overview.tasks.map(
              (item) => _TaskRow(
                item: item,
                expanded: _expandedTask == item.taskName,
                loadingDetail: _loadingTasks.contains(item.taskName),
                daily: _taskDaily[item.taskName],
                onTap: () => _toggleTask(item.taskName),
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryTiles(TaskStatsOverview overview) {
    final today = overview.today;
    final range = overview.range;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _MetricTile(
          label: I18n.today_runs.tr,
          value: '${today.runs}',
          color: AppColors.info,
        ),
        _MetricTile(
          label: I18n.today_success.tr,
          value: '${today.success}',
          color: AppColors.accent,
        ),
        _MetricTile(
          label: I18n.today_failed.tr,
          value: '${today.failed}',
          color: today.failed > 0 ? AppColors.danger : AppColors.textMuted,
        ),
        _MetricTile(
          label: I18n.today_avg_duration.tr,
          value: formatTaskDuration(today.avgDuration),
          color: AppColors.cyan,
        ),
        _MetricTile(
          label: I18n.success_rate.tr,
          value: formatSuccessRate(range.successRate),
          color: range.failed > 0 ? AppColors.warning : AppColors.accent,
        ),
        _MetricTile(
          label: I18n.avg_duration.tr,
          value: formatTaskDuration(range.avgDuration),
          color: AppColors.purple,
        ),
      ],
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.panelHi : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.borderSoft,
          ),
        ),
        child: Text(
          label,
          style: AppText.caption.copyWith(
            color: selected ? AppColors.accent : AppColors.textMuted,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.panelSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppText.caption),
          const SizedBox(height: 4),
          Text(value, style: AppText.number.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _DailyBars extends StatelessWidget {
  const _DailyBars({required this.daily, this.height = 92});

  final List<TaskDailyStat> daily;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (daily.isEmpty || daily.every((e) => e.runs == 0)) {
      return Container(
        height: height,
        alignment: Alignment.center,
        decoration: AppDecorations.softCard(),
        child: Text(I18n.task_stats_empty.tr, style: AppText.caption),
      );
    }
    var maxRuns = 1;
    for (final item in daily) {
      if (item.runs > maxRuns) maxRuns = item.runs;
    }
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 日期标签保持单行：每天预留最小宽度，天数多时横向滚动，
          // 避免 30 天视图里「11-09」被挤成两行。
          const double minSlot = 30;
          final slot = constraints.maxWidth / daily.length;
          final slotWidth = slot < minSlot ? minSlot : slot;
          final chart = SizedBox(
            width: slotWidth * daily.length,
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in daily)
                  SizedBox(
                    width: slotWidth,
                    child: _DailyBar(item: item, maxRuns: maxRuns),
                  ),
              ],
            ),
          );
          if (slotWidth * daily.length <= constraints.maxWidth) {
            return chart;
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: chart,
          );
        },
      ),
    );
  }
}

/// 单日柱子：高度按当日运行次数缩放，柱子内部按成功/失败数量比例分段着色。
class _DailyBar extends StatelessWidget {
  const _DailyBar({required this.item, required this.maxRuns});

  final TaskDailyStat item;
  final int maxRuns;

  @override
  Widget build(BuildContext context) {
    final factor = item.runs == 0 ? 0.0 : item.runs / maxRuns;
    final label =
        item.date.length >= 5 ? item.date.substring(5) : item.date;
    return Tooltip(
      message: '${item.date}\n'
          '${I18n.runs.tr}: ${item.runs}\n'
          '${I18n.success.tr}: ${item.success}\n'
          '${I18n.failed.tr}: ${item.failed}\n'
          '${I18n.avg_duration.tr}: '
          '${formatTaskDuration(item.avgDuration)}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: factor,
                  widthFactor: 1,
                  child: Column(
                    children: [
                      if (item.failed > 0)
                        Expanded(
                          flex: item.failed,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      if (item.success > 0)
                        Expanded(
                          flex: item.success,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(item.failed > 0 ? 0 : 2),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.item,
    required this.expanded,
    required this.loadingDetail,
    required this.daily,
    required this.onTap,
  });

  final TaskStatItem item;
  final bool expanded;
  final bool loadingDetail;
  final List<TaskDailyStat>? daily;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: AppDecorations.softCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: AppRadius.cardR,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: item.lastStatus == 'failed'
                                    ? AppColors.danger
                                    : AppColors.accent,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                // 任务名优先显示中文：i18n 里没有对应词条时回退英文原名
                                item.taskName.tr,
                                style: AppText.body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (item.lastRun != null)
                          Text(
                            '${I18n.last_run.tr}: ${item.lastRun}',
                            style: AppText.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  _TaskMetric(
                    label: I18n.runs.tr,
                    value: '${item.runs}',
                  ),
                  _TaskMetric(
                    label: I18n.success_rate.tr,
                    value: formatSuccessRate(item.successRate),
                  ),
                  _TaskMetric(
                    label: I18n.avg_duration.tr,
                    value: formatTaskDuration(item.avgDuration),
                  ),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 15,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const AppDivider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: loadingDetail
                  ? SizedBox(
                      height: 24,
                      child: Center(
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              I18n.task_daily_detail.tr,
                              style: AppText.caption,
                            ),
                            const Spacer(),
                            Text(
                              '${I18n.success.tr} ${item.success} · '
                              '${I18n.failed.tr} ${item.failed}',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _DailyBars(daily: daily ?? const [], height: 64),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskMetric extends StatelessWidget {
  const _TaskMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppText.body.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: AppText.caption.copyWith(fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class TaskStatsEmptyState extends StatelessWidget {
  const TaskStatsEmptyState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppText.caption),
          const SizedBox(height: 6),
          TextButton(
            onPressed: onRetry,
            child: Text(
              I18n.retry.tr,
              style: AppText.body.copyWith(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}
