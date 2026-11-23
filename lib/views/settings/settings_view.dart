import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/global.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/controller/ctrl_nav.dart';
import 'package:oasx/controller/settings.dart';
import 'package:oasx/service/locale_service.dart';
import 'package:oasx/service/theme_service.dart';
import 'package:oasx/service/ui_prefs_service.dart';
import 'package:oasx/views/common/app_widgets.dart';
import 'package:oasx/views/layout/appbar.dart';

/// 设置页：单列居中（最大宽 720）的分组行式布局。
///
/// 分组顺序：外观（主题 / 主色）、语言、界面、服务（危险区）、账号、关于。
/// 每组为一块扁平面板，组内行间 1px 细线，组间 12。
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: buildPlatformAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppMetrics.pagePadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AppearanceSection(),
                SizedBox(height: AppMetrics.panelGap),
                _LanguageSection(),
                SizedBox(height: AppMetrics.panelGap),
                _InterfaceSection(),
                SizedBox(height: AppMetrics.panelGap),
                _ServerSection(),
                SizedBox(height: AppMetrics.panelGap),
                _AccountSection(),
                SizedBox(height: AppMetrics.panelGap),
                _AboutSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 分组外壳：标题行 + 行列表，行间用 1px 细线分隔。
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.rows,
    this.danger = false,
  });

  final String title;
  final IconData icon;
  final List<Widget> rows;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color tint = danger ? AppColors.danger : AppColors.textSecondary;
    return AppPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 46,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(icon, size: 15, color: tint),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: AppText.sectionTitle.copyWith(
                        color:
                            danger ? AppColors.danger : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const _SettingsHairline(),
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0) const _SettingsHairline(),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsHairline extends StatelessWidget {
  const _SettingsHairline();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: AppColors.borderSoft);
  }
}

/// 通用设置行：左侧标题 / 说明，右侧控件垂直居中。
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.title,
    this.description,
    this.titleColor,
    this.trailing,
  });

  final String title;
  final String? description;
  final Color? titleColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.body.copyWith(
                      color: titleColor ?? AppColors.textPrimary,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 2),
                    Text(description!, style: AppText.caption),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 16),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// 分段式控件容器（主题 / 语言共用）。
class _Segmented extends StatelessWidget {
  const _Segmented({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.panelSoft,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// 分段控件中的一段。
class _Segment extends StatelessWidget {
  const _Segment({
    required this.selected,
    required this.onTap,
    required this.label,
  });

  final bool selected;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.panel : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            border: Border.all(
              color: selected ? AppColors.border : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AppColors.accent : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// 主色圆点选择器：监听 [ThemeService.accent]，点击立即切换。
class _AccentPicker extends StatelessWidget {
  const _AccentPicker();

  @override
  Widget build(BuildContext context) {
    final themeService = Get.find<ThemeService>();
    return Obx(() {
      final AppAccent current = themeService.accent.value;
      final bool dark = themeService.isDarkMode;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < AppAccent.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _AccentDot(
              palette: buildPalette(dark: dark, accent: AppAccent.values[i]),
              selected: AppAccent.values[i] == current,
              label: _labelOf(AppAccent.values[i]),
              onTap: () => themeService.setAccent(AppAccent.values[i]),
            ),
          ],
        ],
      );
    });
  }

  String _labelOf(AppAccent accent) => switch (accent) {
        AppAccent.green => I18n.accent_green.tr,
        AppAccent.blue => I18n.accent_blue.tr,
        AppAccent.indigo => I18n.accent_indigo.tr,
        AppAccent.purple => I18n.accent_purple.tr,
      };
}

/// 单个主色圆点：选中时 2px 主色描边 + 勾选图标，悬停放大。
class _AccentDot extends StatefulWidget {
  const _AccentDot({
    required this.palette,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  State<_AccentDot> createState() => _AccentDotState();
}

class _AccentDotState extends State<_AccentDot> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final Color fill = widget.palette.accent;
    final Color checkColor = widget.palette.accentFg;
    return Tooltip(
      message: widget.label,
      waitDuration: const Duration(milliseconds: 400),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: _hover ? 1.12 : 1,
            duration: const Duration(milliseconds: 120),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 28,
              height: 28,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.selected
                      ? fill
                      : (_hover ? AppColors.borderStrong : AppColors.border),
                  width: widget.selected ? 2 : 1,
                ),
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                ),
                child: widget.selected
                    ? Icon(Icons.check_rounded, size: 13, color: checkColor)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 危险操作按钮：中性底 + 红色描边与文字。
class _DangerActionButton extends StatelessWidget {
  const _DangerActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.danger,
          backgroundColor: Colors.transparent,
          side: BorderSide(color: AppColors.danger.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle:
              const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.power_settings_new_rounded, size: 14),
        label: Text(label, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

/// 文字按钮：次要文字色，悬停可切换为主色 / 危险色。
class _LinkButton extends StatefulWidget {
  const _LinkButton({
    required this.label,
    required this.onPressed,
    this.hoverColor,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? hoverColor;

  @override
  State<_LinkButton> createState() => _LinkButtonState();
}

class _LinkButtonState extends State<_LinkButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final Color color = _hover
        ? (widget.hoverColor ?? AppColors.textPrimary)
        : AppColors.textSecondary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _hover ? AppColors.panelSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final themeService = Get.find<ThemeService>();
    return Obx(() {
      final bool isDark = themeService.isDarkMode;
      return _SettingsSection(
        title: I18n.appearance.tr,
        icon: Icons.palette_outlined,
        rows: [
          _SettingsRow(
            title: I18n.change_theme.tr,
            trailing: _Segmented(
              children: [
                _Segment(
                  selected: !isDark,
                  label: I18n.theme_light.tr,
                  onTap: () => themeService.switchTheme(false),
                ),
                _Segment(
                  selected: isDark,
                  label: I18n.theme_dark.tr,
                  onTap: () => themeService.switchTheme(true),
                ),
              ],
            ),
          ),
          _SettingsRow(
            title: I18n.accent_color.tr,
            description: I18n.accent_color_help.tr,
            trailing: const _AccentPicker(),
          ),
        ],
      );
    });
  }
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection();

  @override
  Widget build(BuildContext context) {
    final localeService = Get.find<LocaleService>();
    return Obx(() {
      final bool isEn = localeService.language.value == 'en-US';
      return _SettingsSection(
        title: I18n.language.tr,
        icon: Icons.translate_rounded,
        rows: [
          _SettingsRow(
            title: I18n.change_language.tr,
            trailing: _Segmented(
              children: [
                _Segment(
                  selected: !isEn,
                  label: I18n.zh_cn.tr,
                  onTap: () => localeService.switchLanguage('zh-CN'),
                ),
                _Segment(
                  selected: isEn,
                  label: I18n.en_us.tr,
                  onTap: () => localeService.switchLanguage('en-US'),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

/// 界面相关开关（资产面板显隐，默认隐藏）。
class _InterfaceSection extends StatelessWidget {
  const _InterfaceSection();

  @override
  Widget build(BuildContext context) {
    final prefs = Get.find<UiPrefsService>();
    return Obx(
      () => _SettingsSection(
        title: I18n.interface.tr,
        icon: Icons.dashboard_customize_outlined,
        rows: [
          _SettingsRow(
            title: I18n.show_assets.tr,
            trailing: Switch.adaptive(
              value: prefs.showAssetsPanel.value,
              onChanged: prefs.setShowAssetsPanel,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}

/// 危险区：结束 OAS 服务（中性底 + 红色文字，确认后 kill）。
class _ServerSection extends StatelessWidget {
  const _ServerSection();

  @override
  Widget build(BuildContext context) {
    return _SettingsSection(
      title: I18n.danger_zone.tr,
      icon: Icons.warning_amber_rounded,
      danger: true,
      rows: [
        _SettingsRow(
          title: I18n.kill_oas_server.tr,
          titleColor: AppColors.danger,
          trailing: _DangerActionButton(
            label: I18n.stop_service.tr,
            onPressed: _confirmKillServer,
          ),
        ),
      ],
    );
  }

  void _confirmKillServer() {
    Get.defaultDialog(
      title: I18n.are_you_sure_kill.tr,
      textCancel: I18n.cancel.tr,
      textConfirm: I18n.confirm.tr,
      onCancel: () {},
      onConfirm: () async => await Get.find<SettingsController>().killServer(),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context) {
    return _SettingsSection(
      title: 'account'.tr,
      icon: Icons.person_outline_rounded,
      rows: [
        _SettingsRow(
          title: I18n.log_out.tr,
          trailing: _LinkButton(
            label: I18n.exit.tr,
            hoverColor: AppColors.danger,
            onPressed: () => Get.offAllNamed('/login'),
          ),
        ),
      ],
    );
  }
}

/// 关于：版本信息与更新器入口。
class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    return _SettingsSection(
      title: I18n.about.tr,
      icon: Icons.info_outline_rounded,
      rows: [
        _SettingsRow(
          title: I18n.current_version.tr,
          trailing: Text(GlobalVar.version, style: AppText.mono),
        ),
        _SettingsRow(
          title: I18n.updater.tr,
          trailing: _LinkButton(
            label: I18n.open_overview.tr,
            onPressed: _openUpdater,
          ),
        ),
      ],
    );
  }

  void _openUpdater() {
    if (!Get.isRegistered<NavCtrl>()) return;
    Get.offAllNamed('/main');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<NavCtrl>()) {
        Get.find<NavCtrl>().openHomePage('Updater');
      }
    });
  }
}
