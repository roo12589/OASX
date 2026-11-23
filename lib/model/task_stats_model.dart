/// 任务运行统计的数据模型，对应后端 /statistics/* 接口。

int _asInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

String? _asString(dynamic value) {
  if (value == null) return null;
  final text = '$value';
  return text.isEmpty ? null : text;
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

List<Map<String, dynamic>> _asMapList(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}

/// 秒数格式化为 mm:ss（超过一小时为 h:mm:ss）。
String formatTaskDuration(double seconds) {
  final total = (seconds.isFinite && seconds > 0) ? seconds.round() : 0;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final secs = total % 60;
  final secText = secs.toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$secText';
  }
  return '${minutes.toString().padLeft(2, '0')}:$secText';
}

String formatSuccessRate(double rate) => '${rate.toStringAsFixed(1)}%';

class TaskSummary {
  final int runs;
  final int success;
  final int failed;
  final double successRate;
  final double avgDuration;
  final double totalDuration;

  const TaskSummary({
    this.runs = 0,
    this.success = 0,
    this.failed = 0,
    this.successRate = 0,
    this.avgDuration = 0,
    this.totalDuration = 0,
  });

  factory TaskSummary.fromJson(Map<String, dynamic> json) {
    return TaskSummary(
      runs: _asInt(json['runs']),
      success: _asInt(json['success']),
      failed: _asInt(json['failed']),
      successRate: _asDouble(json['success_rate']),
      avgDuration: _asDouble(json['avg_duration']),
      totalDuration: _asDouble(json['total_duration']),
    );
  }
}

class TaskRunRecord {
  final int id;
  final String taskName;
  final String startTime;
  final String endTime;
  final double duration;
  final String status;
  final String? error;

  const TaskRunRecord({
    required this.id,
    required this.taskName,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.status,
    this.error,
  });

  bool get isSuccess => status == 'success';

  factory TaskRunRecord.fromJson(Map<String, dynamic> json) {
    return TaskRunRecord(
      id: _asInt(json['id']),
      taskName: _asString(json['task_name']) ?? '',
      startTime: _asString(json['start_time']) ?? '',
      endTime: _asString(json['end_time']) ?? '',
      duration: _asDouble(json['duration']),
      status: _asString(json['status']) ?? 'failed',
      error: _asString(json['error']),
    );
  }
}

class TaskDailyStat {
  final String date;
  final int runs;
  final int success;
  final int failed;
  final double avgDuration;

  const TaskDailyStat({
    required this.date,
    this.runs = 0,
    this.success = 0,
    this.failed = 0,
    this.avgDuration = 0,
  });

  factory TaskDailyStat.fromJson(Map<String, dynamic> json) {
    return TaskDailyStat(
      date: _asString(json['date']) ?? '',
      runs: _asInt(json['runs']),
      success: _asInt(json['success']),
      failed: _asInt(json['failed']),
      avgDuration: _asDouble(json['avg_duration']),
    );
  }
}

class TaskStatItem {
  final String taskName;
  final int runs;
  final int success;
  final int failed;
  final double successRate;
  final double avgDuration;
  final String? lastRun;
  final String? lastStatus;

  const TaskStatItem({
    required this.taskName,
    this.runs = 0,
    this.success = 0,
    this.failed = 0,
    this.successRate = 0,
    this.avgDuration = 0,
    this.lastRun,
    this.lastStatus,
  });

  factory TaskStatItem.fromJson(Map<String, dynamic> json) {
    return TaskStatItem(
      taskName: _asString(json['task_name']) ?? '',
      runs: _asInt(json['runs']),
      success: _asInt(json['success']),
      failed: _asInt(json['failed']),
      successRate: _asDouble(json['success_rate']),
      avgDuration: _asDouble(json['avg_duration']),
      lastRun: _asString(json['last_run']),
      lastStatus: _asString(json['last_status']),
    );
  }
}

class TaskStatsOverview {
  final String scriptName;
  final int days;
  final TaskSummary today;
  final TaskSummary range;
  final List<TaskDailyStat> daily;
  final List<TaskStatItem> tasks;
  final List<TaskRunRecord> recent;

  const TaskStatsOverview({
    this.scriptName = '',
    this.days = 7,
    this.today = const TaskSummary(),
    this.range = const TaskSummary(),
    this.daily = const [],
    this.tasks = const [],
    this.recent = const [],
  });

  factory TaskStatsOverview.fromJson(Map<String, dynamic> json) {
    return TaskStatsOverview(
      scriptName: _asString(json['script_name']) ?? '',
      days: _asInt(json['days']),
      today: TaskSummary.fromJson(_asMap(json['today'])),
      range: TaskSummary.fromJson(_asMap(json['range'])),
      daily: _asMapList(json['daily']).map(TaskDailyStat.fromJson).toList(),
      tasks: _asMapList(json['tasks']).map(TaskStatItem.fromJson).toList(),
      recent: _asMapList(json['recent']).map(TaskRunRecord.fromJson).toList(),
    );
  }
}
