/// 全局默认外观：亮色。
///
/// 需求要求「添加亮色主题并设置为默认」，所以首次启动是亮色，
/// 用户切换后会被 [StorageKey.dark] 覆盖。
const bool kDefaultDarkMode = false;

/// 默认主色标识（[AppAccent] 的 name）。
///
/// 这里用字符串避免 `defaults.dart` 反向依赖 UI 层；读取时由
/// [appAccentFromName] 解析，无法识别则回退到绿色。
const String kDefaultAccent = 'green';

/// 默认隐藏游戏资源检测相关的 UI（资产面板）。
///
/// 需求要求「支持隐藏资源检测相关内容并调整界面，默认隐藏」。
/// 资源检测本身尚未实现，这里只是把占位面板的显示开关关掉。
const bool kDefaultShowAssetsPanel = false;
