class DashboardOverview {
  final DashboardLatest latest;
  final List<DashboardHistoryPoint> history;
  final DeviceStatus device;

  const DashboardOverview({
    required this.latest,
    required this.history,
    required this.device,
  });

  factory DashboardOverview.fromResponses({
    required Map<String, dynamic> latestJson,
    required Map<String, dynamic> historyJson,
    required Map<String, dynamic> deviceJson,
  }) {
    return DashboardOverview(
      latest: DashboardLatest.fromJson(latestJson),
      history: (historyJson['points'] as List<dynamic>?)
              ?.map((item) =>
                  DashboardHistoryPoint.fromJson(item as Map<String, dynamic>?))
              .toList() ??
          [],
      device: DeviceStatus.fromJson(deviceJson),
    );
  }

  // Convenience getters supaya pemanggil (mis. AIScreen) tidak perlu
  // menulis latest.latest.metrics['turbidity']!.value secara manual.
  double get latestTurbidity => latest.metrics['turbidity']?.value ?? 0.0;
  double get latestPh => latest.metrics['ph']?.value ?? 0.0;
  double get latestTds => latest.metrics['tds']?.value ?? 0.0;
  double get latestTemperature => latest.metrics['temperature']?.value ?? 0.0;
}

class DashboardLatest {
  final String period;
  final String updatedLabel;
  final DashboardWarning warning;
  final Map<String, MetricSnapshot> metrics;
  final String currentCondition;

  const DashboardLatest({
    required this.period,
    required this.updatedLabel,
    required this.warning,
    required this.metrics,
    required this.currentCondition,
  });

  factory DashboardLatest.fromJson(Map<String, dynamic> json) {
    final metricsJson = json['metrics'] as Map<String, dynamic>? ?? {};

    return DashboardLatest(
      period: json['period'] as String? ?? '24h',
      updatedLabel: json['updatedLabel'] as String? ?? 'UPDATE 1M AGO',
      warning: DashboardWarning.fromJson(json['warning'] as Map<String, dynamic>?),
      currentCondition: json['currentCondition'] as String? ?? '',
      metrics: {
        'turbidity': MetricSnapshot.fromJson(metricsJson['turbidity'] as Map<String, dynamic>?),
        'ph': MetricSnapshot.fromJson(metricsJson['ph'] as Map<String, dynamic>?),
        'tds': MetricSnapshot.fromJson(metricsJson['tds'] as Map<String, dynamic>?),
        'temperature': MetricSnapshot.fromJson(metricsJson['temperature'] as Map<String, dynamic>?),
      },
    );
  }
}

class DashboardWarning {
  final String title;
  final String subtitle;
  final String level;

  const DashboardWarning({
    required this.title,
    required this.subtitle,
    required this.level,
  });

  factory DashboardWarning.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const DashboardWarning(title: '', subtitle: '', level: 'info');
    }
    return DashboardWarning(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      level: json['level'] as String? ?? 'info',
    );
  }
}

class MetricSnapshot {
  final double value;
  final String unit;
  final String status;
  final String statusLevel;
  final String trend;
  final bool trendUp;

  const MetricSnapshot({
    required this.value,
    required this.unit,
    required this.status,
    required this.statusLevel,
    required this.trend,
    required this.trendUp,
  });

  factory MetricSnapshot.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const MetricSnapshot(
        value: 0.0,
        unit: '',
        status: 'OFF',
        statusLevel: 'info',
        trend: 'No Data',
        trendUp: false,
      );
    }
    return MetricSnapshot(
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '',
      status: json['status'] as String? ?? 'OFF',
      statusLevel: json['statusLevel'] as String? ?? 'info',
      trend: json['trend'] as String? ?? '',
      trendUp: json['trendUp'] as bool? ?? false,
    );
  }
}

class DashboardHistoryPoint {
  final String label;
  final double x;
  final double y;

  const DashboardHistoryPoint({
    required this.label,
    required this.x,
    required this.y,
  });

  factory DashboardHistoryPoint.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const DashboardHistoryPoint(label: '', x: 0, y: 0);
    }
    return DashboardHistoryPoint(
      label: json['label'] as String? ?? '',
      x: (json['x'] as num?)?.toDouble() ?? 0.0,
      y: (json['y'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DeviceStatus {
  final String name;
  final String ip;
  final bool online;
  final List<SensorStatus> sensors;

  const DeviceStatus({
    required this.name,
    required this.ip,
    required this.online,
    required this.sensors,
  });

  factory DeviceStatus.fromJson(Map<String, dynamic> json) {
    return DeviceStatus(
      name: json['name'] as String? ?? 'Unknown Device',
      ip: json['ip'] as String? ?? '0.0.0.0',
      online: json['online'] as bool? ?? false,
      sensors: (json['sensors'] as List<dynamic>?)
              ?.map((item) => SensorStatus.fromJson(item as Map<String, dynamic>?))
              .toList() ??
          [],
    );
  }
}

class SensorStatus {
  final String name;
  final bool online;

  const SensorStatus({
    required this.name,
    required this.online,
  });

  factory SensorStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const SensorStatus(name: '', online: false);
    }
    return SensorStatus(
      name: json['name'] as String? ?? '',
      online: json['online'] as bool? ?? false,
    );
  }
}