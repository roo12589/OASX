import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';

/// 轻提示类型，配色与语义图标由 [AppToast] 统一处理
enum AppToastType { success, error, warning, info }

/// 顶部居中的轻提示（类似 Ant Design Message）
///
/// 与系统通知无关，只用于应用内的操作反馈。
/// 单条展示、自动消失、点击可立即关闭。
class AppToast {
  AppToast._();

  static OverlayEntry? _current;

  static void success(String message, {Duration? duration}) =>
      show(message, type: AppToastType.success, duration: duration);

  static void error(String message, {Duration? duration}) =>
      show(message, type: AppToastType.error, duration: duration);

  static void warning(String message, {Duration? duration}) =>
      show(message, type: AppToastType.warning, duration: duration);

  static void info(String message, {Duration? duration}) =>
      show(message, type: AppToastType.info, duration: duration);

  static void show(String message,
      {AppToastType type = AppToastType.info, Duration? duration}) {
    final overlay = Get.key.currentState?.overlay;
    if (overlay == null || message.trim().isEmpty) return;

    _removeCurrent();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastCard(
        message: message,
        type: type,
        duration: duration ?? const Duration(seconds: 2),
        onDismiss: () {
          if (identical(_current, entry)) {
            _current = null;
            if (entry.mounted) entry.remove();
          }
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  static void _removeCurrent() {
    final entry = _current;
    _current = null;
    if (entry != null && entry.mounted) entry.remove();
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
  });

  final String message;
  final AppToastType type;
  final Duration duration;
  final VoidCallback onDismiss;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -0.3),
    end: Offset.zero,
  ).animate(_fade);

  Timer? _timer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    if (_dismissing) return;
    _dismissing = true;
    _timer?.cancel();
    if (mounted) await _controller.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 页面中间偏上，水平居中
    final top = (MediaQuery.sizeOf(context).height * 0.12).clamp(16.0, 140.0);
    final (icon, color) = switch (widget.type) {
      AppToastType.success => (Icons.check_circle_rounded, AppColors.accent),
      AppToastType.error => (Icons.error_rounded, AppColors.danger),
      AppToastType.warning => (Icons.warning_amber_rounded, AppColors.warning),
      AppToastType.info => (Icons.info_rounded, AppColors.info),
    };

    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Center(
          // 保持卡片自身高度，避免撑满整页把提示挤到页面中间
          heightFactor: 1,
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: GestureDetector(
                onTap: _dismiss,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.panel,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: color),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.message,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
