import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/config/translation/i18n_content.dart';
import 'package:oasx/views/common/app_widgets.dart';

/// 脚本状态（与 lib/model/script_model.dart 的 ScriptState 保持一致）
enum BannerState { inactive, running, warning, updating }

/// 中间顶部的摘要头：脚本名 + 调度器状态 + 控制按钮。
///
/// 纯色面板，无渐变 / 光晕 / 阴影，整体高度不超过 104。
class OverviewBanner extends StatelessWidget {
  const OverviewBanner({
    super.key,
    required this.title,
    required this.state,
    required this.onToggleScript,
    required this.onRunOnce,
    this.height = 96,
  });

  final String title;
  final BannerState state;
  final VoidCallback onToggleScript;
  final VoidCallback onRunOnce;
  final double height;

  @override
  Widget build(BuildContext context) {
    final running = state == BannerState.running;
    return AppPanel(
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _StateDot(state: state),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _stateLabel(state),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(
                              color: _stateColor(state),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _BannerButton(
                icon: running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                label: running ? 'STOP' : 'START',
                primary: true,
                onTap: onToggleScript,
              ),
              const SizedBox(width: 8),
              _BannerButton(
                icon: Icons.playlist_play_rounded,
                label: 'ONCE',
                primary: false,
                onTap: onRunOnce,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _stateLabel(BannerState state) => switch (state) {
        BannerState.running => I18n.running.tr,
        BannerState.inactive => I18n.no_task.tr,
        BannerState.warning => 'WARNING',
        BannerState.updating => 'SYNCING',
      };

  Color _stateColor(BannerState state) => switch (state) {
        BannerState.running => AppColors.accent,
        BannerState.inactive => AppColors.textMuted,
        BannerState.warning => AppColors.warning,
        BannerState.updating => AppColors.info,
      };
}

class _StateDot extends StatelessWidget {
  const _StateDot({required this.state});
  final BannerState state;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      BannerState.running => AppColors.accent,
      BannerState.inactive => AppColors.textMuted,
      BannerState.warning => AppColors.warning,
      BannerState.updating => AppColors.info,
    };
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _BannerButton extends StatefulWidget {
  const _BannerButton({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  State<_BannerButton> createState() => _BannerButtonState();
}

class _BannerButtonState extends State<_BannerButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final primary = widget.primary;
    final background = primary
        ? (_hover ? AppColors.accent.withValues(alpha: 0.9) : AppColors.accent)
        : (_hover ? AppColors.panelHover : Colors.transparent);
    final foreground = primary ? AppColors.accentFg : AppColors.textSecondary;
    final borderColor = primary
        ? AppColors.accent
        : (_hover ? AppColors.borderStrong : AppColors.border);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 33,
          padding: EdgeInsets.symmetric(horizontal: primary ? 14 : 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 14, color: foreground),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.1,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
