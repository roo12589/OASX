import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/controller/ctrl_nav.dart';
import 'package:oasx/service/theme_service.dart';
import 'package:oasx/utils/platform_utils.dart';
import 'package:oasx/views/layout/script_tab_bar.dart';
import 'package:oasx/views/layout/title.dart';

/// 顶部应用工具栏（窗口边框与标题栏由操作系统绘制）
PreferredSizeWidget buildPlatformAppBar(
  BuildContext context, {
  bool isCollapsed = false,
}) {
  final platform = PlatformUtils.platfrom();
  return switch (platform) {
    PlatformType.windows => _windowAppbar(context, isCollapsed: isCollapsed),
    PlatformType.linux => _desktopAppbar(context, isCollapsed: isCollapsed),
    PlatformType.macOS => _desktopAppbar(context, isCollapsed: isCollapsed),
    PlatformType.android =>
      _mobileTabletAppbar(context, isCollapsed: isCollapsed),
    PlatformType.iOS => _mobileTabletAppbar(context, isCollapsed: isCollapsed),
    _ => _desktopAppbar(context, isCollapsed: isCollapsed),
  };
}

/// 标题栏外壳：固定高度、背景与底部 1px 细线。
class _TitleBarShell extends StatelessWidget {
  const _TitleBarShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppMetrics.titleBarHeight,
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: child,
    );
  }
}

/// 标题栏图标按钮：28×28、图标 16、hover 使用 panelHi、圆角 6。
class _BarIconButton extends StatefulWidget {
  const _BarIconButton({
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.selected = false,
    this.iconSize = 16,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool selected;
  final double iconSize;

  @override
  State<_BarIconButton> createState() => _BarIconButtonState();
}

class _BarIconButtonState extends State<_BarIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final tint = widget.selected
        ? AppColors.accent
        : (enabled ? AppColors.textSecondary : AppColors.textMuted);
    final button = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.selected || (_hover && enabled)
                ? AppColors.panelHi
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
          child: Icon(widget.icon, size: widget.iconSize, color: tint),
        ),
      ),
    );
    if (widget.tooltip == null) return button;
    return Tooltip(message: widget.tooltip!, child: button);
  }
}

/// 功能分组之间的 1px 竖分割线。
class _BarDivider extends StatelessWidget {
  const _BarDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppMetrics.gapSmall - 2),
      child: Container(width: 1, height: 18, color: AppColors.borderSoft),
    );
  }
}

PreferredSizeWidget _windowAppbar(BuildContext context, {bool? isCollapsed}) {
  return PreferredSize(
    preferredSize: const Size.fromHeight(AppMetrics.titleBarHeight),
    child: _TitleBarShell(
      child: Row(
        children: [
          if (isCollapsed == true) ...[
            const SizedBox(width: 8),
            _BarIconButton(
              icon: Icons.menu_rounded,
              iconSize: 18,
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ],
          // 左侧固定宽度标题区，避免被标签挤走
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: getTitle(),
            ),
          ),
          const SizedBox(width: 8),
          // 标签区自适应剩余空间，可横向滚动
          const Expanded(child: ScriptTabBar()),
          const SizedBox(width: 8),
          const _CaptionActions(),
        ],
      ),
    ),
  );
}

/// 首页固定页面入口按钮（更新器 / 工具）
///
/// 只切到首页对应子页，不影响当前脚本标签，避免用户在脚本页误触后
/// 找不回原来的脚本。
class _HomeEntryActions extends StatelessWidget {
  const _HomeEntryActions();

  @override
  Widget build(BuildContext context) {
    return GetX<NavCtrl>(builder: (controller) {
      final isHome = controller.isHomeScript;
      final menu = controller.selectedMenu.value;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BarIconButton(
            icon: Icons.system_update_alt_rounded,
            selected: isHome && menu == 'Updater',
            tooltip: I18n.updater.tr,
            onPressed: () => controller.openHomePage('Updater'),
          ),
          const SizedBox(width: 6),
          _BarIconButton(
            icon: Icons.handyman_outlined,
            selected: isHome && menu == 'Tool',
            tooltip: I18n.tool.tr,
            onPressed: () => controller.openHomePage('Tool'),
          ),
        ],
      );
    });
  }
}

/// 右侧功能按钮（窗口的最小化 / 最大化 / 关闭由系统标题栏提供）
class _CaptionActions extends StatelessWidget {
  const _CaptionActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 首页固定入口：更新器 / 工具（重做 UI 时被弄丢的两个页面）
        if (Get.currentRoute == '/main' && Get.isRegistered<NavCtrl>()) ...[
          const _HomeEntryActions(),
          const _BarDivider(),
          // 「更多」：收纳添加配置 / 排序 / 隐藏任务
          const ScriptToolsButton(),
          const _BarDivider(),
        ],
        _BarIconButton(
          icon: Icons.palette_outlined,
          tooltip: I18n.change_theme.tr,
          onPressed: () {
            final theme = Get.find<ThemeService>();
            theme.toggle();
          },
        ),
        const SizedBox(width: 6),
        _BarIconButton(
          icon: Icons.settings_outlined,
          tooltip: I18n.setting.tr,
          onPressed: () => Get.toNamed('/settings'),
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}

PreferredSizeWidget _desktopAppbar(BuildContext context, {bool? isCollapsed}) {
  return PreferredSize(
    preferredSize: const Size.fromHeight(AppMetrics.titleBarHeight),
    child: _TitleBarShell(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            if (isCollapsed == true) ...[
              _BarIconButton(
                icon: Icons.menu_rounded,
                iconSize: 18,
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
              const SizedBox(width: 6),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: getTitle(),
            ),
            const SizedBox(width: 8),
            const Expanded(child: ScriptTabBar()),
          ],
        ),
      ),
    ),
  );
}

PreferredSizeWidget _mobileTabletAppbar(BuildContext context,
    {bool? isCollapsed}) {
  return AppBar(
    backgroundColor: AppColors.bg,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    title: getTitle(),
    actions: const [
      SizedBox(width: 200, child: ScriptTabBar()),
      SizedBox(width: 8),
    ],
  );
}
