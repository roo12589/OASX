import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/utils/platform_utils.dart';
import 'package:window_manager/window_manager.dart';

/// 窗口初始化。
///
/// 保留系统原生标题栏：最小化 / 最大化 / 关闭交给操作系统处理，
/// 这样高 DPI、贴边分屏、双击标题栏最大化等行为都与系统一致。
class WindowService extends GetxService {
  @override
  Future<void> onInit() async {
    if (PlatformUtils.isDesktop) {
      await windowManager.ensureInitialized();
      const windowOptions = WindowOptions(
        size: Size(1200, 800),
        minimumSize: Size(960, 640),
        center: true,
        skipTaskbar: false,
        title: 'OASX',
        titleBarStyle: TitleBarStyle.normal,
      );
      await windowManager.waitUntilReadyToShow(windowOptions, () async {
        await windowManager.show();
        await windowManager.focus();
      });
    }
    super.onInit();
  }
}
