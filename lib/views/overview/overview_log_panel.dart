import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/component/log/log_mixin.dart';
import 'package:oasx/component/log/log_store.dart';
import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/views/common/app_widgets.dart';
import 'package:oasx/views/overview/task_run_history_pane.dart';
import 'package:oasx/views/overview/task_stats_pane.dart';

/// 中间日志面板。
///
/// Tab：日志 / 任务统计 / 运行记录
/// - 日志：实时日志与历史日志共用一个入口，内部通过「实时 / 历史」切换
/// - 级别筛选：全部 / INFO / WARNING / ERROR，实时与历史共用同一套级别筛选
/// - 自动滚动：由 LogMixin 的滚动回调注册表驱动，只在实时日志可见时生效
/// - 折叠：折叠时面板高度收缩为标题栏（不再占满）
class OverviewLogPanel extends StatefulWidget {
  const OverviewLogPanel({
    super.key,
    required this.controller,
    required this.errorCount,
  });

  final LogMixin controller;
  final int errorCount;

  @override
  State<OverviewLogPanel> createState() => _OverviewLogPanelState();
}

class _OverviewLogPanelState extends State<OverviewLogPanel> {
  static const double _headerHeight = 44;

  int _tabIndex = 0;

  /// 日志 Tab 内是否查看历史日志。
  bool _logHistory = false;

  @override
  Widget build(BuildContext context) {
    // 折叠状态放在 controller 里，父级布局才知道要不要收缩高度
    return Obx(() {
      final collapsed = widget.controller.collapseLog.value;
      return AppPanel(
        padding: EdgeInsets.zero,
        clip: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: _headerHeight, child: _header(collapsed)),
            const AppDivider(),
            if (!collapsed)
              Expanded(
                child: IndexedStack(
                  index: _tabIndex,
                  children: [
                    _LogPane(
                      controller: widget.controller,
                      history: _logHistory,
                      onHistoryChanged: (value) {
                        setState(() => _logHistory = value);
                      },
                    ),
                    TaskStatsPane(
                      scriptName: widget.controller.logStoreName,
                      active: _tabIndex == 1,
                    ),
                    TaskRunHistoryPane(
                      scriptName: widget.controller.logStoreName,
                      active: _tabIndex == 2,
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _header(bool collapsed) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _TabButton(
                    label: I18n.log.tr,
                    selected: _tabIndex == 0,
                    badge: widget.errorCount,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  _TabButton(
                    label: I18n.task_stats.tr,
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  _TabButton(
                    label: I18n.task_run_history.tr,
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          _logActions(),
          const SizedBox(width: 2),
          _PanelIconButton(
            icon: Icon(
              collapsed ? Icons.unfold_more_rounded : Icons.unfold_less_rounded,
            ),
            tooltip: collapsed ? I18n.expand.tr : I18n.collapse.tr,
            onPressed: widget.controller.toggleCollapse,
          ),
        ],
      ),
    );
  }

  Widget _logActions() {
    // 实时日志专属操作：历史日志、任务统计、运行记录下不显示。
    if (_tabIndex != 0 || _logHistory) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(
          () => _PanelIconButton(
            icon: Icon(
              widget.controller.autoScroll.value
                  ? Icons.flash_on_rounded
                  : Icons.flash_off_rounded,
            ),
            tooltip: I18n.auto_scroll.tr,
            selected: widget.controller.autoScroll.value,
            onPressed: widget.controller.toggleAutoScroll,
          ),
        ),
        const SizedBox(width: 2),
        _PanelIconButton(
          icon: const Icon(Icons.content_copy_rounded),
          tooltip: I18n.copy_log.tr,
          onPressed: widget.controller.copyLogs,
        ),
        const SizedBox(width: 2),
        _PanelIconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          tooltip: I18n.clear_log.tr,
          onPressed: widget.controller.clearLogAndStore,
        ),
      ],
    );
  }
}

/// 下划线式标签：选中项主色文字 + 2px 底部指示。
class _TabButton extends StatefulWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final labelColor = selected
        ? AppColors.accent
        : (_hover ? AppColors.textPrimary : AppColors.textSecondary);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color:
                _hover && !selected ? AppColors.panelSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.2,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                          color: labelColor,
                        ),
                      ),
                      if (widget.badge > 0) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.accentDark
                                : AppColors.panelSoft,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${widget.badge}',
                            style: AppText.caption.copyWith(
                              fontSize: 10,
                              height: 1.1,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.accent
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (selected)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 0,
                  child: Container(height: 2, color: AppColors.accent),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 紧凑工具按钮：24×24，图标 14，hover 使用 panelHi。
class _PanelIconButton extends StatefulWidget {
  const _PanelIconButton({
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.selected = false,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool selected;

  @override
  State<_PanelIconButton> createState() => _PanelIconButtonState();
}

class _PanelIconButtonState extends State<_PanelIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final selected = widget.selected;
    final background = selected
        ? AppColors.accentDark
        : (_hover && enabled ? AppColors.panelHi : Colors.transparent);
    final tint = selected
        ? AppColors.accent
        : (_hover && enabled ? AppColors.textPrimary : AppColors.textSecondary);

    final button = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(6),
          ),
          child: IconTheme(
            data: IconThemeData(size: 14, color: tint),
            child: widget.icon,
          ),
        ),
      ),
    );

    if (widget.tooltip == null) return button;
    return Tooltip(message: widget.tooltip!, child: button);
  }
}

/// 统一空态：24 图标 + caption 文案。
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.message,
    this.icon = Icons.notes_rounded,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: AppColors.textMuted),
          const SizedBox(height: 6),
          Text(message, style: AppText.caption),
        ],
      ),
    );
  }
}

/// 实时日志滚动列表
class _LogList extends StatefulWidget {
  const _LogList({required this.controller, this.levelFilter});

  final LogMixin controller;

  /// 为空表示不过滤；否则按级别过滤（INFO / ERROR / ...）
  final String? levelFilter;

  @override
  State<_LogList> createState() => _LogListState();
}

class _LogListState extends State<_LogList> {
  final _scrollController = ScrollController();

  late final LogScrollCallback _onScrollRequest;

  @override
  void initState() {
    super.initState();
    _onScrollRequest = ({
      bool isJump = false,
      bool force = false,
      int scrollOffset = -1,
    }) {
      if (!mounted) return;
      if (!force && !widget.controller.autoScroll.value) return;
      // IndexedStack 里未显示的列表也有 clients，这里只滚当前可见的那个，
      // 否则会把隐藏 Tab 也滚到底（无害但浪费）。
      if (!_scrollController.hasClients) return;
      _scheduleToBottom();
    };
    widget.controller.registerScrollCallback(_onScrollRequest);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scheduleToBottom());
  }

  @override
  void dispose() {
    widget.controller.unregisterScrollCallback(_onScrollRequest);
    _scrollController.dispose();
    super.dispose();
  }

  void _scheduleToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  List<String> _filter(List<String> all) {
    final level = widget.levelFilter;
    if (level == null || level.isEmpty) return all;
    return all
        .where((e) => RegExp('\\b$level\\b', caseSensitive: false).hasMatch(e))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final logs = _filter(List<String>.from(widget.controller.logs));
      if (logs.isEmpty) {
        return _EmptyState(message: I18n.no_data.tr);
      }
      return NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (!_scrollController.hasClients) return false;
          final max = _scrollController.position.maxScrollExtent;
          final current = _scrollController.offset;
          final atBottom = current >= (max - 60);
          if (atBottom != widget.controller.autoScroll.value) {
            widget.controller.autoScroll.value = atBottom;
          }
          return false;
        },
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(12, 6, 8, 10),
          itemCount: logs.length,
          itemBuilder: (context, index) => _LogLine(text: logs[index]),
        ),
      );
    });
  }
}

/// 单行日志：级别 + 时间 + 消息，行高固定 21。
class _LogLine extends StatelessWidget {
  const _LogLine({required this.text});

  final String text;

  static final RegExp _timePattern = RegExp(r'^(\d{2}:\d{2}:\d{2})(\.\d{3})?');
  static final RegExp _levelPattern =
      RegExp(r'^\s*(INFO|WARNING|ERROR|CRITICAL|DEBUG)');

  static const double _rowHeight = 21;
  static const double _levelWidth = 62;
  static const double _timeWidth = 86;

  TextStyle get _mono => AppText.mono.copyWith(fontSize: 11.5, height: 1.3);

  @override
  Widget build(BuildContext context) {
    final timeMatch = _timePattern.firstMatch(text);
    if (timeMatch == null) {
      return SizedBox(
        height: _rowHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SelectableText(
            text,
            maxLines: 1,
            style: _mono.copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final time = timeMatch.group(0)!;
    final rest = text.substring(time.length);
    final levelMatch = _levelPattern.firstMatch(rest);

    var level = '';
    var body = rest;
    if (levelMatch != null) {
      level = levelMatch.group(1)!;
      body = rest.substring(levelMatch.end);
    }

    return SizedBox(
      height: _rowHeight,
      child: Row(
        children: [
          SizedBox(
            width: _levelWidth,
            child: Text(
              level,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _mono.copyWith(
                color: _levelColor(level),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(
            width: _timeWidth,
            child: Text(
              time,
              maxLines: 1,
              style: _mono.copyWith(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              body.trimLeft(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _mono.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Color _levelColor(String level) {
    return switch (level) {
      'INFO' => AppColors.textSecondary,
      'WARNING' => AppColors.warning,
      'ERROR' || 'CRITICAL' => AppColors.danger,
      'DEBUG' => AppColors.textMuted,
      _ => AppColors.textMuted,
    };
  }
}

/// 统一的日志页：实时日志与历史日志共享一个入口。
class _LogPane extends StatefulWidget {
  const _LogPane({
    required this.controller,
    required this.history,
    required this.onHistoryChanged,
  });

  final LogMixin controller;
  final bool history;
  final ValueChanged<bool> onHistoryChanged;

  @override
  State<_LogPane> createState() => _LogPaneState();
}

class _LogPaneState extends State<_LogPane> {
  String _level = '';

  Widget _sourceChips() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LevelChip(
          label: I18n.log_live.tr,
          selected: !widget.history,
          color: AppColors.accent,
          onTap: () => widget.onHistoryChanged(false),
        ),
        const SizedBox(width: 4),
        _LevelChip(
          label: I18n.history_log.tr,
          selected: widget.history,
          color: AppColors.accent,
          onTap: () => widget.onHistoryChanged(true),
        ),
      ],
    );
  }

  Widget _liveFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
      child: Row(
        children: [
          _sourceChips(),
          const SizedBox(width: 10),
          for (final level in const ['', 'INFO', 'WARNING', 'ERROR']) ...[
            _LevelChip(
              label: level.isEmpty ? I18n.log_all.tr : level,
              selected: _level == level,
              color: switch (level) {
                'INFO' => AppColors.info,
                'WARNING' => AppColors.warning,
                'ERROR' => AppColors.danger,
                _ => AppColors.textSecondary,
              },
              onTap: () => setState(() => _level = level),
            ),
            const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.history) _liveFilterBar(),
        Expanded(
          child: widget.history
              ? _HistoryPane(
                  controller: widget.controller,
                  leading: _sourceChips(),
                )
              : _LogList(
                  controller: widget.controller,
                  levelFilter: _level.isEmpty ? null : _level,
                ),
        ),
      ],
    );
  }
}

/// 历史日志：按日期查看已落盘的日志
class _HistoryPane extends StatefulWidget {
  const _HistoryPane({required this.controller, this.leading});

  final LogMixin controller;

  /// 放置在筛选栏最前面的额外控件（用于「实时 / 历史」切换）。
  final Widget? leading;

  @override
  State<_HistoryPane> createState() => _HistoryPaneState();
}

class _HistoryPaneState extends State<_HistoryPane> {
  List<DateTime> _dates = const [];
  DateTime? _selectedDate;
  List<PersistedLog> _entries = const [];
  String _level = '';
  final _keywordController = TextEditingController();
  bool _loading = false;
  bool _inited = false;

  @override
  void initState() {
    super.initState();
    _loadDates();
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  Future<void> _loadDates() async {
    setState(() => _loading = true);
    final dates = await widget.controller.logStore.availableDates();
    if (!mounted) return;
    setState(() {
      _dates = dates;
      _selectedDate = dates.isNotEmpty ? dates.first : null;
      _loading = false;
      _inited = true;
    });
    if (_selectedDate != null) await _loadEntries();
  }

  Future<void> _loadEntries() async {
    final day = _selectedDate;
    if (day == null) return;
    setState(() => _loading = true);
    final entries = await widget.controller.logStore.readDay(
      day,
      level: _level.isEmpty ? null : _level,
      keyword: _keywordController.text,
    );
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  String _dateLabel(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (!_inited || _dates.isEmpty) {
      // 加载中/无历史时也保留筛选栏，确保「实时 / 历史」切换始终可用。
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _filterBar(),
          const AppDivider(),
          Expanded(
            child: !_inited
                ? Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.accent,
                      ),
                    ),
                  )
                : _EmptyState(
                    message: I18n.no_history.tr,
                    icon: Icons.history_toggle_off_rounded,
                  ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _filterBar(),
        const AppDivider(),
        Expanded(
          child: _loading
              ? Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accent,
                    ),
                  ),
                )
              : (_entries.isEmpty
                  ? _EmptyState(message: I18n.no_data.tr)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 6, 8, 10),
                      itemCount: _entries.length,
                      itemBuilder: (context, index) =>
                          _LogLine(text: _entries[index].text),
                    )),
        ),
      ],
    );
  }

  Widget _filterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (widget.leading != null) widget.leading!,
          // 日期下拉：固定宽度，避免日期加载前后按钮宽度变化导致筛选栏伸缩。
          SizedBox(
            width: 120,
            height: 30,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: AppColors.panelSoft,
                borderRadius: BorderRadius.circular(AppRadius.input),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<DateTime>(
                  value: _selectedDate,
                  isDense: true,
                  isExpanded: true,
                  dropdownColor: AppColors.panelHi,
                  style: AppText.body,
                  icon: Icon(Icons.expand_more_rounded,
                      size: 14, color: AppColors.textMuted),
                  hint: Text(
                    '--',
                    style: AppText.body.copyWith(color: AppColors.textMuted),
                  ),
                  items: _dates
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(_dateLabel(d), style: AppText.body),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _selectedDate = v);
                    _loadEntries();
                  },
                ),
              ),
            ),
          ),
          // 级别筛选
          for (final level in const ['', 'INFO', 'WARNING', 'ERROR'])
            _LevelChip(
              label: level.isEmpty ? I18n.log_all.tr : level,
              selected: _level == level,
              color: switch (level) {
                'INFO' => AppColors.info,
                'WARNING' => AppColors.warning,
                'ERROR' => AppColors.danger,
                _ => AppColors.textSecondary,
              },
              onTap: () {
                setState(() => _level = level);
                _loadEntries();
              },
            ),
          // 关键字
          Container(
            width: 150,
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: AppColors.panelSoft,
              borderRadius: BorderRadius.circular(AppRadius.input),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: _keywordController,
                    style: AppText.body,
                    cursorColor: AppColors.accent,
                    onSubmitted: (_) => _loadEntries(),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: I18n.log_search_hint.tr,
                      hintStyle: AppText.caption,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _PanelIconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: I18n.log_reload.tr,
            onPressed: _loadDates,
          ),
        ],
      ),
    );
  }
}

/// 历史日志的扁平级别筛选按钮。
class _LevelChip extends StatefulWidget {
  const _LevelChip({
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
  State<_LevelChip> createState() => _LevelChipState();
}

class _LevelChipState extends State<_LevelChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.panelHi
                : (_hover ? AppColors.panelSoft : Colors.transparent),
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
          // 不要用 Container.alignment：在 Wrap 的松散约束下会被撑满整行，
          // 导致历史日志筛选栏里的级别标签纵向排列。
          child: Center(
            widthFactor: 1,
            child: Text(
              widget.label,
              style: AppText.caption.copyWith(
                color: selected ? widget.color : AppColors.textMuted,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
