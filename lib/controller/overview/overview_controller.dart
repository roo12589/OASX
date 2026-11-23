import 'package:get/get.dart';

import 'package:oasx/api/api_client.dart';
import 'package:oasx/component/log/log_mixin.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/controller/ctrl_nav.dart';
import 'package:oasx/model/script_model.dart';
import 'package:oasx/model/task_item_model.dart';
import 'package:oasx/service/script_service.dart';
import 'package:oasx/service/ui_prefs_service.dart';
import 'package:oasx/views/common/app_toast.dart';
import 'package:oasx/views/overview/overview_model.dart';
import 'package:oasx/views/overview/task_schedule_actions.dart';

/// 总览控制器：任务列表聚合、搜索、任务操作
class OverviewController extends GetxController with LogMixin {
  String name;
  final scriptService = Get.find<ScriptService>();
  late final scriptModel = scriptService.findScriptModel(name)!;

  /// 日志按脚本（配置名）分目录存储，避免多个配置的日志混在一起
  @override
  String get logStoreName => name.isEmpty ? 'default' : name;

  /// 是否显示全部任务
  final showAll = false.obs;

  /// 是否处于搜索态
  final searching = false.obs;

  /// 搜索关键字
  final searchKeyword = ''.obs;

  /// 资源检测（资产）面板的显隐，交给全局 UiPrefsService 持久化
  UiPrefsService get uiPrefs => Get.find<UiPrefsService>();

  OverviewController({required this.name});

  /// 标题：优先脚本名
  String get displayTitle {
    if (name.isEmpty) return 'OASX';
    return name;
  }

  /// 错误日志计数
  int get errorCount =>
      logs.where((e) => e.contains('ERROR') || e.contains('CRITICAL')).length;

  /// 左栏日期分布
  List<DateBucket> get dateBuckets => buildDateBuckets(
        pending: scriptModel.pendingTaskList,
        waiting: scriptModel.waitingTaskList,
        weekdayLabel: weekdayLabelCn,
        todayLabel: I18n.today.tr,
        upcomingTimes: _runningTime != null ? [_runningTime!] : null,
      );

  /// 8 天窗口之外还有任务时，给出一个「更远」的提示，避免用户误以为任务丢了
  String? get farthestTaskLabel {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    DateTime? farthest;
    for (final task in [
      ...scriptModel.pendingTaskList,
      ...scriptModel.waitingTaskList,
    ]) {
      final dt = task.nextRunDateTime;
      if (dt == null) continue;
      if (dt.isBefore(now)) continue;
      if (dt.difference(start).inDays < 8) continue;
      if (farthest == null || dt.isAfter(farthest)) farthest = dt;
    }
    if (farthest == null) return null;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${farthest.year}-${two(farthest.month)}-${two(farthest.day)}';
  }

  DateTime? get _runningTime => scriptModel.runningTask.value.nextRunDateTime;

  /// 聚合出左栏要展示的任务行
  List<TaskRow> buildRows() {
    final model = scriptModel;
    final rows = <TaskRow>[];
    final running = model.runningTask.value;
    if (!running.isAllEmpty()) {
      rows.add(TaskRow(model: running, state: TaskRowState.running));
    }
    final keyword = searchKeyword.value.trim().toLowerCase();
    bool matches(TaskItemModel item) =>
        keyword.isEmpty || item.taskName.toLowerCase().contains(keyword);

    for (final item in model.pendingTaskList) {
      if (item.isAllEmpty() || !matches(item)) continue;
      rows.add(TaskRow(model: item, state: TaskRowState.pending));
    }
    for (final item in model.waitingTaskList) {
      if (item.isAllEmpty() || !matches(item)) continue;
      rows.add(TaskRow(model: item, state: TaskRowState.waiting));
    }
    // 「全部任务」：补上尚未排进调度队列的任务，给它们一个进入配置的入口
    if (showAll.value && Get.isRegistered<NavCtrl>()) {
      final shown = rows.map((e) => e.model.taskName).toSet();
      for (final group in Get.find<NavCtrl>().scriptMenuJson.values) {
        for (final task in group) {
          if (task.isEmpty || task == 'Overview' || shown.contains(task)) {
            continue;
          }
          if (keyword.isNotEmpty && !task.toLowerCase().contains(keyword)) {
            continue;
          }
          rows.add(TaskRow(
            model: TaskItemModel(task, ''),
            state: TaskRowState.idle,
          ));
          shown.add(task);
        }
      }
    }
    rows.sort((a, b) {
      final ta = a.model.nextRunDateTime;
      final tb = b.model.nextRunDateTime;
      if (ta == null && tb == null) return 0;
      if (ta == null) return 1;
      if (tb == null) return -1;
      return ta.compareTo(tb);
    });
    return rows;
  }

  // ---------------------------- 交互 ----------------------------

  void toggleShowAll() => showAll.value = !showAll.value;

  void toggleSearch() {
    searching.value = !searching.value;
    if (!searching.value) searchKeyword.value = '';
  }

  void setSearchKeyword(String value) => searchKeyword.value = value;

  Future<void> toggleScript() async {
    if (scriptModel.state.value != ScriptState.running) {
      scriptService.startScript(name);
      clearLog();
      AppToast.info('${I18n.running.tr}: $name');
    } else {
      scriptService.stopScript(name);
    }
  }

  Future<void> runNow(TaskItemModel model) async {
    if (model.taskName.isEmpty) return;
    await _setNextRun(model.taskName, runNowTarget());
  }

  /// 立即等待：把时间推后一点，让它退出待跑队列
  Future<void> waitNow(TaskItemModel model) async {
    if (model.taskName.isEmpty) return;
    await _setNextRun(model.taskName, waitNowTarget());
  }

  /// 置底：推到一年后
  Future<void> bury(TaskItemModel model) async {
    if (model.taskName.isEmpty) return;
    await _setNextRun(model.taskName, buryTarget());
  }

  /// 快捷面板里选定的具体时间
  Future<void> setNextRun(TaskItemModel model, DateTime target) async {
    if (model.taskName.isEmpty) return;
    await _setNextRun(model.taskName, target);
  }

  Future<void> runNextTaskNow() async {
    final rows = buildRows();
    if (rows.isEmpty) return;
    await runNow(rows.first.model);
  }

  Future<void> _setNextRun(String task, DateTime when) async {
    final value = formatNextRun(when);
    final success = await ApiClient().putScriptArg(
      name,
      task,
      'scheduler',
      'next_run',
      'string',
      value,
    );
    if (success) {
      AppToast.success('$task ${I18n.task_next_run_updated_to.tr}: $value');
      scriptService.wsService.send(name, 'get_schedule');
    } else {
      AppToast.error(I18n.update_task_next_run_failed.tr);
    }
  }

  void openTaskSetting(TaskItemModel model) {
    if (model.taskName.isEmpty) return;
    // 调度列表里可能有菜单未收录的任务，直接按任务名打开配置页
    Get.find<NavCtrl>().openTaskConfig(model.taskName);
  }
}
