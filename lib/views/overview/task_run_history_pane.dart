import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/api/api_client.dart';
import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/model/task_stats_model.dart';
import 'package:oasx/views/common/app_widgets.dart';
import 'package:oasx/views/overview/task_stats_pane.dart';

/// 运行记录：分页查看后端持久化的任务运行明细。
class TaskRunHistoryPane extends StatefulWidget {
  const TaskRunHistoryPane({
    super.key,
    required this.scriptName,
    this.active = true,
  });

  final String scriptName;

  /// 仅当所在 Tab 被选中时才请求数据。
  final bool active;

  @override
  State<TaskRunHistoryPane> createState() => _TaskRunHistoryPaneState();
}

class _TaskRunHistoryPaneState extends State<TaskRunHistoryPane> {
  static const int _pageSize = 50;

  String _status = '';
  int _rangeDays = 7;
  String _taskName = '';
  List<String> _taskOptions = const [];

  List<TaskRunRecord> _records = const [];
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.active) {
      _activate();
    }
  }

  @override
  void didUpdateWidget(covariant TaskRunHistoryPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scriptName != widget.scriptName) {
      _taskOptions = const [];
      _taskName = '';
      _records = const [];
      _total = 0;
      _loading = true;
      _error = null;
      if (widget.active) {
        _activate();
      }
      return;
    }
    if (widget.active && !oldWidget.active) {
      _activate();
    }
  }

  void _activate() {
    _loadTasks();
    _load(reset: true);
  }

  String _dateOf(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String get _startDate {
    final now = DateTime.now();
    return _dateOf(now.subtract(Duration(days: _rangeDays - 1)));
  }

  String get _endDate => _dateOf(DateTime.now());

  Future<void> _loadTasks() async {
    Map<String, dynamic>? data;
    try {
      data = await ApiClient().getStatsOverview(widget.scriptName, days: 30);
    } catch (_) {
      data = null;
    }
    if (!mounted || data == null) return;
    final overview = TaskStatsOverview.fromJson(data);
    final options = overview.tasks.map((e) => e.taskName).toList();
    setState(() {
      _taskOptions = options;
      if (_taskName.isNotEmpty && !options.contains(_taskName)) {
        _taskName = '';
      }
    });
  }

  Future<void> _load({bool reset = false}) async {
    if (_loadingMore && !reset) return;
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _records = const [];
        _total = 0;
      });
    } else {
      setState(() => _loadingMore = true);
    }

    Map<String, dynamic>? data;
    try {
      data = await ApiClient().getTaskRunRecords(
        widget.scriptName,
        taskName: _taskName,
        status: _status,
        startDate: _startDate,
        endDate: _endDate,
        limit: _pageSize,
        offset: reset ? 0 : _records.length,
      );
    } catch (_) {
      data = null;
    }
    if (!mounted) return;
    if (data == null) {
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = I18n.network_error.tr;
      });
      return;
    }

    final items = <TaskRunRecord>[];
    final rawItems = data['items'];
    if (rawItems is List) {
      for (final item in rawItems.whereType<Map>()) {
        items.add(TaskRunRecord.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    final total = data['total'];
    setState(() {
      _records = reset ? items : [..._records, ...items];
      _total = total is num ? total.toInt() : 0;
      _loading = false;
      _loadingMore = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _filterBar(),
        const AppDivider(),
        Expanded(child: _body()),
      ],
    );
  }

  Widget _filterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 6),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _taskDropdown(),
                  const SizedBox(width: 8),
                  for (final status in const ['', 'success', 'failed']) ...[
                    _FilterChip(
                      label: switch (status) {
                        'success' => I18n.success.tr,
                        'failed' => I18n.failed.tr,
                        _ => I18n.all_status.tr,
                      },
                      selected: _status == status,
                      color: switch (status) {
                        'success' => AppColors.accent,
                        'failed' => AppColors.danger,
                        _ => AppColors.textSecondary,
                      },
                      onTap: () {
                        if (_status == status) return;
                        setState(() => _status = status);
                        _load(reset: true);
                      },
                    ),
                    const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 6),
                  for (final days in const [1, 7, 30]) ...[
                    _FilterChip(
                      label: switch (days) {
                        1 => I18n.today.tr,
                        7 => I18n.last_7_days.tr,
                        _ => I18n.last_30_days.tr,
                      },
                      selected: _rangeDays == days,
                      color: AppColors.info,
                      onTap: () {
                        if (_rangeDays == days) return;
                        setState(() => _rangeDays = days);
                        _load(reset: true);
                      },
                    ),
                    const SizedBox(width: 4),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('${I18n.records_total.tr}: $_total', style: AppText.caption),
          const SizedBox(width: 4),
          AppIconButton(
            icon: const Icon(Icons.refresh_rounded, size: 14),
            size: 26,
            tooltip: I18n.log_reload.tr,
            onPressed: () {
              _loadTasks();
              _load(reset: true);
            },
          ),
        ],
      ),
    );
  }

  Widget _taskDropdown() {
    final options = <String>['', ..._taskOptions];
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.panelSoft,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _taskName,
          isDense: true,
          dropdownColor: AppColors.panelHi,
          style: AppText.body,
          icon: Icon(Icons.expand_more_rounded,
              size: 14, color: AppColors.textMuted),
          items: options
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(
                      // 任务名走 i18n，没有对应词条时回退英文原名
                      e.isEmpty ? I18n.all_tasks.tr : e.tr,
                      style: AppText.body,
                    ),
                  ))
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() => _taskName = value);
            _load(reset: true);
          },
        ),
      ),
    );
  }

  Widget _body() {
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
    if (_error != null && _records.isEmpty) {
      return TaskStatsEmptyState(
        message: _error!,
        onRetry: () {
          _loadTasks();
          _load(reset: true);
        },
      );
    }
    if (_records.isEmpty) {
      return Center(
        child: Text(I18n.task_runs_empty.tr, style: AppText.caption),
      );
    }

    final hasMore = _records.length < _total;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      itemCount: _records.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _records.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: _loadingMore
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.accent,
                      ),
                    )
                  : TextButton(
                      onPressed: _load,
                      child: Text(
                        I18n.load_more.tr,
                        style:
                            AppText.body.copyWith(color: AppColors.accent),
                      ),
                    ),
            ),
          );
        }
        return _RecordRow(record: _records[index]);
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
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
            color: selected ? color : AppColors.borderSoft,
          ),
        ),
        child: Text(
          label,
          style: AppText.caption.copyWith(
            color: selected ? color : AppColors.textMuted,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});

  final TaskRunRecord record;

  @override
  Widget build(BuildContext context) {
    final success = record.isSuccess;
    final statusColor = success ? AppColors.accent : AppColors.danger;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: AppDecorations.softCard(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        // 任务名走 i18n，没有对应词条时回退英文原名
                        record.taskName.tr,
                        style: AppText.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatTaskDuration(record.duration),
                      style: AppText.mono,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(record.startTime, style: AppText.caption),
                if (record.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Tooltip(
                      message: record.error!,
                      child: Text(
                        record.error!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          color: success
                              ? AppColors.textMuted
                              : AppColors.danger,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: success ? AppColors.accentChip : AppColors.dangerSoft,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              success ? I18n.success.tr : I18n.failed.tr,
              style: AppText.caption.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
