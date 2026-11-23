import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/controller/ctrl_nav.dart';
import 'package:oasx/controller/home_menu.dart';

/// 首页子页切换条：主页 / 更新器 / 工具。
///
/// 与脚本标签保持同一套分段式视觉：panelSoft 底、1px 细描边、
/// 选中项 panel 底 + 主色文字 + 2px 底部指示。
class HomeSubNav extends StatelessWidget {
  const HomeSubNav({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<NavCtrl>(builder: (controller) {
      final current = controller.selectedMenu.value;
      return Padding(
        padding: const EdgeInsets.only(bottom: AppMetrics.gap),
        child: SizedBox(
          height: 34,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.panelSoft,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Row(
                children: [
                  for (final menu in kHomeMenuOrder) ...[
                    _HomeSubNavItem(
                      icon: _iconOf(menu),
                      label: _labelOf(menu),
                      selected: current == menu,
                      onTap: () => controller.switchContent(menu),
                    ),
                    const SizedBox(width: 2),
                  ],
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  static IconData _iconOf(String menu) => switch (menu) {
        'Updater' => Icons.system_update_alt_rounded,
        'Tool' => Icons.handyman_outlined,
        _ => Icons.home_rounded,
      };

  static String _labelOf(String menu) => switch (menu) {
        'Updater' => I18n.updater.tr,
        'Tool' => I18n.tool.tr,
        _ => I18n.home.tr,
      };
}

class _HomeSubNavItem extends StatefulWidget {
  const _HomeSubNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_HomeSubNavItem> createState() => _HomeSubNavItemState();
}

class _HomeSubNavItemState extends State<_HomeSubNavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? AppColors.textPrimary
        : (_hover ? AppColors.textPrimary : AppColors.textSecondary);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: widget.selected
                ? AppColors.panel
                : (_hover ? AppColors.panelHi : Colors.transparent),
            borderRadius: BorderRadius.circular(AppRadius.chip),
            border:
                widget.selected ? Border.all(color: AppColors.border) : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, size: 14, color: color),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      fontWeight:
                          widget.selected ? FontWeight.w600 : FontWeight.w400,
                      color: color,
                    ),
                  ),
                ],
              ),
              if (widget.selected)
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 1,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
