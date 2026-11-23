import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/model/task_item_model.dart';
import 'package:oasx/views/common/app_widgets.dart';
import 'package:oasx/views/overview/overview_model.dart';
import 'package:oasx/views/overview/taskitem_view.dart';

/// 左侧任务列表面板
class TaskListPanel extends StatefulWidget {
  const TaskListPanel({
    super.key,
    required this.rows,
    required this.showAll,
    required this.searching,
    required this.onToggleAll,
    required this.onToggleSearch,
    required this.onSearchChanged,
    required this.onRunNow,
    required this.onWaitNow,
    required this.onBury,
    required this.onSetNextRun,
    required this.onOpenSetting,
  });

  final List<TaskRow> rows;
  final bool showAll;
  final bool searching;
  final VoidCallback onToggleAll;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<TaskItemModel> onRunNow;
  final ValueChanged<TaskItemModel> onWaitNow;
  final ValueChanged<TaskItemModel> onBury;
  final void Function(TaskItemModel model, DateTime target) onSetNextRun;
  final ValueChanged<TaskItemModel> onOpenSetting;

  @override
  State<TaskListPanel> createState() => _TaskListPanelState();
}

class _TaskListPanelState extends State<TaskListPanel> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          if (widget.searching) _searchBar(),
          const AppDivider(),
          Expanded(
            child: widget.rows.isEmpty
                ? _EmptyTasks(
                    showAll: widget.showAll,
                    onToggleAll: widget.onToggleAll,
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: widget.rows.length,
                    separatorBuilder: (context, index) =>
                        const AppDivider(indent: 12),
                    itemBuilder: (context, index) {
                      final row = widget.rows[index];
                      return TaskItemView(
                        key:
                            ValueKey('${row.state.name}-${row.model.taskName}'),
                        model: row.model,
                        state: row.state,
                        onRunNow: () => widget.onRunNow(row.model),
                        onWaitNow: () => widget.onWaitNow(row.model),
                        onBury: () => widget.onBury(row.model),
                        onSetNextRun: (target) =>
                            widget.onSetNextRun(row.model, target),
                        onOpenSetting: () => widget.onOpenSetting(row.model),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
        child: Row(
          children: [
            Text(I18n.tasks.tr, style: AppText.sectionTitle),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${I18n.others.tr} ${widget.rows.length} ${I18n.items.tr}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption,
              ),
            ),
            AppIconButton(
              icon: Icon(
                widget.searching
                    ? Icons.search_off_rounded
                    : Icons.search_rounded,
                size: 14,
              ),
              size: 26,
              tooltip: I18n.search_task.tr,
              onPressed: widget.onToggleSearch,
            ),
            const SizedBox(width: 4),
            AppIconButton(
              icon: Icon(
                widget.showAll
                    ? Icons.view_agenda_rounded
                    : Icons.view_agenda_outlined,
                size: 14,
              ),
              size: 26,
              tooltip: widget.showAll
                  ? I18n.show_scheduled_tasks.tr
                  : I18n.show_all_tasks.tr,
              onPressed: widget.onToggleAll,
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.panelSoft,
          borderRadius: BorderRadius.circular(AppRadius.input),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: widget.onSearchChanged,
                autofocus: true,
                style: AppText.body.copyWith(fontSize: 12.5),
                cursorColor: AppColors.accent,
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: I18n.search_task.tr,
                  hintStyle: AppText.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.showAll, required this.onToggleAll});

  final bool showAll;
  final VoidCallback onToggleAll;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 22, color: AppColors.textMuted),
          const SizedBox(height: 8),
          Text(I18n.no_task.tr, style: AppText.caption),
          const SizedBox(height: 6),
          // 没有调度任务时，给出进入全部任务配置的入口
          TextButton.icon(
            onPressed: onToggleAll,
            icon: Icon(
              showAll ? Icons.view_agenda_rounded : Icons.view_agenda_outlined,
              size: 13,
            ),
            label: Text(
              showAll ? I18n.show_scheduled_tasks.tr : I18n.show_all_tasks.tr,
              style: const TextStyle(fontSize: 11.5),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
