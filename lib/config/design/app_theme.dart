import 'package:flutter/material.dart';

/// 可选主色。
///
/// 主色只影响强调色及其衍生（选中底色 / 浅容器 / 前景），
/// 中性色与语义色（danger / warning / info）保持不变。
enum AppAccent { green, blue, indigo, purple }

/// 把持久化的字符串解析回 [AppAccent]，无法识别时回退到绿色。
AppAccent appAccentFromName(String? name) => AppAccent.values.firstWhere(
      (e) => e.name == name,
      orElse: () => AppAccent.green,
    );

/// 一套完整的配色。亮色 / 暗色各一份，界面只通过 [AppColors] 取色。
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.bg,
    required this.bgDeep,
    required this.panel,
    required this.panelSoft,
    required this.panelHi,
    required this.panelHover,
    required this.border,
    required this.borderSoft,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentDark,
    required this.accentChip,
    required this.accentChipText,
    required this.accentFg,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.info,
    required this.cyan,
    required this.purple,
    required this.assetGold,
    required this.assetJade,
    required this.assetAp,
    required this.assetBlue,
    required this.assetPurple,
    required this.assetRed,
    required this.assetTeal,
    required this.shadow,
  });

  final Brightness brightness;

  // 背景层级（由深到浅或由浅到深，按语义命名）
  final Color bg;
  final Color bgDeep;
  final Color panel;
  final Color panelSoft;
  final Color panelHi;
  final Color panelHover;

  // 描边
  final Color border;
  final Color borderSoft;
  final Color borderStrong;

  // 文本
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  // 强调色
  final Color accent;

  /// 主色浅容器 / 选中底色。
  final Color accentDark;

  /// 浅色高亮块（如「今天」日期格）。
  final Color accentChip;
  final Color accentChipText;

  /// 强调色底上的前景色
  final Color accentFg;

  // 语义色
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color warningSoft;
  final Color info;
  final Color cyan;
  final Color purple;

  // 资产图标色
  final Color assetGold;
  final Color assetJade;
  final Color assetAp;
  final Color assetBlue;
  final Color assetPurple;
  final Color assetRed;
  final Color assetTeal;

  /// 浮层阴影
  final Color shadow;

  bool get isDark => brightness == Brightness.dark;

  /// 默认主色（green）的调色板，兼容既有 `AppPalette.dark` 调用。
  static final AppPalette dark =
      buildPalette(dark: true, accent: AppAccent.green);

  /// 默认主色（green）的调色板，兼容既有 `AppPalette.light` 调用。
  static final AppPalette light =
      buildPalette(dark: false, accent: AppAccent.green);
}

/// 主色相关的一组颜色。
class _AccentColors {
  const _AccentColors({
    required this.accent,
    required this.container,
    required this.fg,
    required this.chipText,
  });

  final Color accent;
  final Color container;
  final Color fg;
  final Color chipText;
}

_AccentColors _accentColors(AppAccent accent, bool dark) {
  switch (accent) {
    case AppAccent.green:
      return dark
          ? const _AccentColors(
              accent: Color(0xFF34D399),
              container: Color(0xFF10291F),
              fg: Color(0xFF06231A),
              chipText: Color(0xFF34D399),
            )
          : const _AccentColors(
              accent: Color(0xFF16A34A),
              container: Color(0xFFE8F7EF),
              fg: Color(0xFFFFFFFF),
              chipText: Color(0xFF0B4B2B),
            );
    case AppAccent.blue:
      return dark
          ? const _AccentColors(
              accent: Color(0xFF60A5FA),
              container: Color(0xFF0F1E33),
              fg: Color(0xFF0B1B33),
              chipText: Color(0xFF60A5FA),
            )
          : const _AccentColors(
              accent: Color(0xFF2563EB),
              container: Color(0xFFE8F0FE),
              fg: Color(0xFFFFFFFF),
              chipText: Color(0xFF0B2A5E),
            );
    case AppAccent.indigo:
      return dark
          ? const _AccentColors(
              accent: Color(0xFF818CF8),
              container: Color(0xFF1A1833),
              fg: Color(0xFF141233),
              chipText: Color(0xFF818CF8),
            )
          : const _AccentColors(
              accent: Color(0xFF4F46E5),
              container: Color(0xFFECEBFE),
              fg: Color(0xFFFFFFFF),
              chipText: Color(0xFF1E1B6B),
            );
    case AppAccent.purple:
      return dark
          ? const _AccentColors(
              accent: Color(0xFFA78BFA),
              container: Color(0xFF241533),
              fg: Color(0xFF1E1030),
              chipText: Color(0xFFA78BFA),
            )
          : const _AccentColors(
              accent: Color(0xFF7C3AED),
              container: Color(0xFFF2EAFE),
              fg: Color(0xFFFFFFFF),
              chipText: Color(0xFF2E1065),
            );
  }
}

/// 按亮/暗与主色构建调色板。
///
/// 中性色、语义色固定；强调色及其衍生色由 [accent] 推导。
AppPalette buildPalette({
  required bool dark,
  AppAccent accent = AppAccent.green,
}) {
  final a = _accentColors(accent, dark);
  return AppPalette(
    brightness: dark ? Brightness.dark : Brightness.light,
    // 背景
    bg: dark ? const Color(0xFF101215) : const Color(0xFFF6F7F9),
    bgDeep: dark ? const Color(0xFF0B0D0F) : const Color(0xFFEEF0F3),
    panel: dark ? const Color(0xFF16181C) : const Color(0xFFFFFFFF),
    panelSoft: dark ? const Color(0xFF1B1E23) : const Color(0xFFF8F9FA),
    panelHi: dark ? const Color(0xFF21252B) : const Color(0xFFF1F3F5),
    panelHover: dark ? const Color(0xFF272C33) : const Color(0xFFE9ECEF),
    // 描边
    border: dark ? const Color(0xFF2A2F36) : const Color(0xFFE4E7EB),
    borderSoft: dark ? const Color(0xFF23272D) : const Color(0xFFEDEFF2),
    borderStrong: dark ? const Color(0xFF3A4048) : const Color(0xFFD3D8DE),
    // 文本
    textPrimary: dark ? const Color(0xFFE8EAED) : const Color(0xFF1F2329),
    textSecondary: dark ? const Color(0xFFA0A7B0) : const Color(0xFF5C6570),
    textMuted: dark ? const Color(0xFF6E7681) : const Color(0xFF8B939D),
    // 强调色
    accent: a.accent,
    accentDark: a.container,
    accentChip: a.container,
    accentChipText: a.chipText,
    accentFg: a.fg,
    // 语义色
    danger: dark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
    dangerSoft: dark ? const Color(0xFF2A1617) : const Color(0xFFFEF2F2),
    warning: dark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
    warningSoft: dark ? const Color(0xFF2A2114) : const Color(0xFFFFF7ED),
    info: dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
    cyan: dark ? const Color(0xFF5FD0DC) : const Color(0xFF0891B2),
    purple: dark ? const Color(0xFFB58CF0) : const Color(0xFF7C3AED),
    // 资产图标色
    assetGold: dark ? const Color(0xFFE0A94B) : const Color(0xFFB5791A),
    assetJade: dark ? const Color(0xFFE0655A) : const Color(0xFFCF4B3F),
    assetAp: dark ? const Color(0xFFDD8A45) : const Color(0xFFC06A1E),
    assetBlue: dark ? const Color(0xFF6FA8D8) : const Color(0xFF2C7BC0),
    assetPurple: dark ? const Color(0xFFA97BE8) : const Color(0xFF7B4FC4),
    assetRed: dark ? const Color(0xFFD9605E) : const Color(0xFFC0392F),
    assetTeal: dark ? const Color(0xFF57BFA6) : const Color(0xFF1E8E78),
    // 仅浮层使用的中性阴影
    shadow: dark ? const Color(0x59000000) : const Color(0x0F0F172A),
  );
}

/// 当前生效的调色板。
///
/// 由 [ThemeService] 在切换主题 / 主色时写入；[AppColors] 转发到它。
/// 用普通全局变量而不是直接读 `Get.isDarkMode`，是为了让纯 Dart 单测
/// 也能直接切主题，不依赖 GetX 的 binding。
AppPalette currentPalette = AppPalette.light;

bool _currentDark = false;
AppAccent _currentAccent = AppAccent.green;

/// 当前是否暗色（供 ThemeData 构建使用）。
bool get currentDark => _currentDark;

/// 当前主色（供 ThemeData 构建使用）。
AppAccent get currentAccent => _currentAccent;

/// 按亮/暗与主色重建全局调色板。
///
/// 未传的参数沿用当前值，因此可以只切主题或只切主色。
void applyPalette({bool? dark, AppAccent? accent}) {
  _currentDark = dark ?? _currentDark;
  _currentAccent = accent ?? _currentAccent;
  currentPalette = buildPalette(dark: _currentDark, accent: _currentAccent);
}

/// 当前主题对应的颜色。
///
/// 这类静态 getter 会跟随 [currentPalette]，因此所有 widget 里
/// 直接用 `AppColors.xxx` 即可自动适配亮/暗与主色，无需改调用点。
abstract final class AppColors {
  static AppPalette get _p => currentPalette;

  static Color get bg => _p.bg;
  static Color get bgDeep => _p.bgDeep;
  static Color get panel => _p.panel;
  static Color get panelSoft => _p.panelSoft;
  static Color get panelHi => _p.panelHi;
  static Color get panelHover => _p.panelHover;

  static Color get border => _p.border;
  static Color get borderSoft => _p.borderSoft;
  static Color get borderStrong => _p.borderStrong;

  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get textMuted => _p.textMuted;

  static Color get accent => _p.accent;
  static Color get accentDark => _p.accentDark;
  static Color get accentChip => _p.accentChip;
  static Color get accentChipText => _p.accentChipText;
  static Color get accentFg => _p.accentFg;

  static Color get danger => _p.danger;
  static Color get dangerSoft => _p.dangerSoft;
  static Color get warning => _p.warning;
  static Color get warningSoft => _p.warningSoft;
  static Color get info => _p.info;
  static Color get cyan => _p.cyan;
  static Color get purple => _p.purple;

  static Color get assetGold => _p.assetGold;
  static Color get assetJade => _p.assetJade;
  static Color get assetAp => _p.assetAp;
  static Color get assetBlue => _p.assetBlue;
  static Color get assetPurple => _p.assetPurple;
  static Color get assetRed => _p.assetRed;
  static Color get assetTeal => _p.assetTeal;

  static Color get shadow => _p.shadow;

  /// 按 context 的主题取调色板（构建 ThemeData 等无 currentPalette 场景）
  static AppPalette of(BuildContext context) => buildPalette(
        dark: Theme.of(context).brightness == Brightness.dark,
        accent: _currentAccent,
      );
}

abstract final class AppRadius {
  static const double panel = 12;
  static const double card = 8;
  static const double chip = 6;
  static const double button = 8;
  static const double input = 6;

  static const BorderRadius panelR = BorderRadius.all(Radius.circular(panel));
  static const BorderRadius cardR = BorderRadius.all(Radius.circular(card));
  static const BorderRadius chipR = BorderRadius.all(Radius.circular(chip));
}

abstract final class AppMetrics {
  static const double titleBarHeight = 48;

  /// 面板间距 / 常规间距。
  static const double gap = 12;

  /// 面板间距（语义别名，与 [gap] 相同）。
  static const double panelGap = 12;

  static const double gapSmall = 8;
  static const double pagePadding = 16;
  static const double panelPadding = 16;
}

abstract final class AppDecorations {
  /// 面板：1px 描边、圆角 12、默认无阴影。
  ///
  /// 仅浮层（菜单 / 弹窗 / Toast）需要阴影时才传 `shadow: true`。
  static BoxDecoration panel({
    Color? color,
    Color? borderColor,
    double radius = AppRadius.panel,
    bool shadow = false,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.panel,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? AppColors.border),
      boxShadow: shadow
          ? [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );
  }

  static BoxDecoration softCard({Color? color, double radius = AppRadius.card}) {
    return BoxDecoration(
      color: color ?? AppColors.panelSoft,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.borderSoft),
    );
  }

  static BoxDecoration get hairline => BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 1),
        ),
      );
}

/// 文本样式快捷入口
abstract final class AppText {
  static TextStyle get pageTitle => TextStyle(
        fontSize: 17,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.2,
      );

  static TextStyle get sectionTitle => TextStyle(
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get body => TextStyle(
        fontSize: 13,
        height: 1.45,
        color: AppColors.textPrimary,
      );

  static TextStyle get label => TextStyle(
        fontSize: 12,
        height: 1.35,
        color: AppColors.textSecondary,
      );

  static TextStyle get caption => TextStyle(
        fontSize: 11,
        height: 1.3,
        color: AppColors.textMuted,
      );

  static TextStyle get mono => TextStyle(
        fontSize: 12,
        height: 1.5,
        color: AppColors.textSecondary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get number => TextStyle(
        fontSize: 18,
        height: 1.15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
