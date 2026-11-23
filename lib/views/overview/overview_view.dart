import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/config/design/app_theme.dart';
import 'package:oasx/controller/ctrl_nav.dart';
import 'package:oasx/model/script_model.dart';
import 'package:oasx/views/asset/asset_panel.dart';
import 'package:oasx/views/overview/date_distribution_panel.dart';
import 'package:oasx/views/overview/overview_banner.dart';
import 'package:oasx/views/overview/overview_log_panel.dart';
import 'package:oasx/views/overview/task_list_panel.dart';
import 'package:oasx/controller/overview/overview_controller.dart';

/// 总览页：三列布局
///   左：任务日期分布 + 任务列表
///   中：横幅 + 日志面板
///   右：资产面板
class Overview extends StatelessWidget {
  const Overview({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final navCtrl = Get.find<NavCtrl>();
    final controller = Get.put<OverviewController>(
      OverviewController(name: navCtrl.selectedScript.value),
      tag: navCtrl.selectedScript.value,
    );

    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    if (isPortrait) return _PortraitOverview(controller: controller);
    return _DesktopOverview(controller: controller);
  }
}

class _DesktopOverview extends StatelessWidget {
  const _DesktopOverview({required this.controller});

  final OverviewController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = constraints.maxWidth;
        // 左列限制在 300–360；窄窗口（< 900）固定收窄到 300，避免中列被挤压
        final leftWidth =
            total < 900 ? 300.0 : (total * 0.30).clamp(300.0, 360.0).toDouble();
        final rightWidth = (total * 0.35).clamp(320.0, 520.0).toDouble();
        final showRight =
            controller.uiPrefs.showAssetsPanel.value && total >= 1120;
        final showLeft = total >= 780;

        return Padding(
          padding: const EdgeInsets.all(AppMetrics.pagePadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showLeft) ...[
                SizedBox(
                  width: leftWidth,
                  child: _LeftColumn(controller: controller),
                ),
                const SizedBox(width: AppMetrics.panelGap),
              ],
              Expanded(child: _CenterColumn(controller: controller)),
              if (showRight) ...[
                const SizedBox(width: AppMetrics.panelGap),
                SizedBox(width: rightWidth, child: const AssetPanel()),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PortraitOverview extends StatelessWidget {
  const _PortraitOverview({required this.controller});

  final OverviewController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppMetrics.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CenterColumn(controller: controller, fixedLogHeight: 420),
          const SizedBox(height: AppMetrics.panelGap),
          if (controller.uiPrefs.showAssetsPanel.value) ...[
            const SizedBox(height: 300, child: AssetPanel()),
            const SizedBox(height: AppMetrics.panelGap),
          ],
          const SizedBox(height: AppMetrics.panelGap),
          SizedBox(height: 560, child: _LeftColumn(controller: controller)),
        ],
      ),
    );
  }
}

class _LeftColumn extends StatelessWidget {
  const _LeftColumn({required this.controller});

  final OverviewController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final buckets = controller.dateBuckets;
      final totalCount = buckets.fold<int>(0, (sum, e) => sum + e.count);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DateDistributionPanel(
            buckets: buckets,
            totalCount: totalCount,
            farthestLabel: controller.farthestTaskLabel,
          ),
          const SizedBox(height: AppMetrics.panelGap),
          Expanded(
            child: TaskListPanel(
              rows: controller.buildRows(),
              showAll: controller.showAll.value,
              searching: controller.searching.value,
              onToggleAll: controller.toggleShowAll,
              onToggleSearch: controller.toggleSearch,
              onSearchChanged: controller.setSearchKeyword,
              onRunNow: controller.runNow,
              onWaitNow: controller.waitNow,
              onBury: controller.bury,
              onSetNextRun: controller.setNextRun,
              onOpenSetting: controller.openTaskSetting,
            ),
          ),
        ],
      );
    });
  }
}

class _CenterColumn extends StatelessWidget {
  const _CenterColumn({required this.controller, this.fixedLogHeight});

  final OverviewController controller;
  final double? fixedLogHeight;

  @override
  Widget build(BuildContext context) {
    final banner = Obx(() {
      final state = controller.scriptModel.state.value;
      return OverviewBanner(
        title: controller.displayTitle,
        state: switch (state) {
          ScriptState.running => BannerState.running,
          ScriptState.inactive => BannerState.inactive,
          ScriptState.warning => BannerState.warning,
          ScriptState.updating => BannerState.updating,
        },
        onToggleScript: controller.toggleScript,
        onRunOnce: controller.runNextTaskNow,
      );
    });

    final logPanel = Obx(
      () => OverviewLogPanel(
        controller: controller,
        errorCount: controller.errorCount,
      ),
    );

    // 摘要头保持固定高度，不再随折叠状态拉伸；
    // 展开时日志占满剩余空间，折叠时收成标题栏并停靠在底部。
    return Obx(() {
      final collapsed = controller.collapseLog.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          banner,
          const SizedBox(height: AppMetrics.panelGap),
          if (fixedLogHeight != null)
            SizedBox(
              height: collapsed ? kLogHeaderHeight : fixedLogHeight,
              child: logPanel,
            )
          else if (collapsed) ...[
            const Spacer(),
            SizedBox(height: kLogHeaderHeight, child: logPanel),
          ] else
            Expanded(child: logPanel),
        ],
      );
    });
  }
}

/// 日志面板折叠时保留的高度（44 标题栏 + 1px 分隔线）
const double kLogHeaderHeight = 45;
