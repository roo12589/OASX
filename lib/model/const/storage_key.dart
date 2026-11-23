enum StorageKey {
  dark,
  language,
  username,
  password,
  address,

  /// 配置选项卡的显示顺序（List<String>，不含 Home）
  tabOrder,

  /// 被隐藏的配置选项卡（List<String>）
  hiddenTabs,

  /// 是否显示资产（资源检测）面板
  showAssetsPanel,

  /// 系统通知总开关（bool，默认 false，见 NotificationService）
  systemNotify,

  /// 可选主色（String，默认 green，见 AppAccent）
  accent,
}
