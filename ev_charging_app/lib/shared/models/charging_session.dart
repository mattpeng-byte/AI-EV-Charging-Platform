enum SessionStatus { idle, connecting, charging, completed, error }

class ChargingSession {
  final String id;
  final String stationId;
  final String portId;
  final DateTime startTime;
  final SessionStatus status;
  final int startSoc;
  final int currentSoc;
  final int targetSoc;
  final double energyKwh;
  final double costNtd;
  final int estimatedMinutesRemaining;
  final DateTime? endTime;

  const ChargingSession({
    required this.id,
    required this.stationId,
    required this.portId,
    required this.startTime,
    required this.status,
    this.startSoc = 0,
    this.currentSoc = 0,
    this.targetSoc = 100,
    this.energyKwh = 0.0,
    this.costNtd = 0.0,
    this.estimatedMinutesRemaining = 0,
    this.endTime,
  });

  factory ChargingSession.fromJson(Map<String, dynamic> json) {
    return ChargingSession(
      id: json['id'] as String,
      stationId: json['station_id'] as String,
      portId: json['port_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      status: SessionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SessionStatus.idle,
      ),
      startSoc: json['start_soc'] as int? ?? 0,
      currentSoc: json['current_soc'] as int? ?? 0,
      targetSoc: json['target_soc'] as int? ?? 100,
      energyKwh: (json['energy_kwh'] as num?)?.toDouble() ?? 0.0,
      costNtd: (json['cost_ntd'] as num?)?.toDouble() ?? 0.0,
      estimatedMinutesRemaining:
          json['estimated_minutes_remaining'] as int? ?? 0,
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'station_id': stationId,
        'port_id': portId,
        'start_time': startTime.toIso8601String(),
        'status': status.name,
        'start_soc': startSoc,
        'current_soc': currentSoc,
        'target_soc': targetSoc,
        'energy_kwh': energyKwh,
        'cost_ntd': costNtd,
        'estimated_minutes_remaining': estimatedMinutesRemaining,
        if (endTime != null) 'end_time': endTime!.toIso8601String(),
      };

  ChargingSession copyWith({
    String? id,
    String? stationId,
    String? portId,
    DateTime? startTime,
    SessionStatus? status,
    int? startSoc,
    int? currentSoc,
    int? targetSoc,
    double? energyKwh,
    double? costNtd,
    int? estimatedMinutesRemaining,
    DateTime? endTime,
  }) {
    return ChargingSession(
      id: id ?? this.id,
      stationId: stationId ?? this.stationId,
      portId: portId ?? this.portId,
      startTime: startTime ?? this.startTime,
      status: status ?? this.status,
      startSoc: startSoc ?? this.startSoc,
      currentSoc: currentSoc ?? this.currentSoc,
      targetSoc: targetSoc ?? this.targetSoc,
      energyKwh: energyKwh ?? this.energyKwh,
      costNtd: costNtd ?? this.costNtd,
      estimatedMinutesRemaining:
          estimatedMinutesRemaining ?? this.estimatedMinutesRemaining,
      endTime: endTime ?? this.endTime,
    );
  }
}

class ChargingEstimate {
  final int estimatedMinutes;
  final double estimatedCostNtd;
  final double estimatedEnergyKwh;
  final int startSoc;
  final int targetSoc;
  final double stationPowerKw;

  const ChargingEstimate({
    required this.estimatedMinutes,
    required this.estimatedCostNtd,
    required this.estimatedEnergyKwh,
    required this.startSoc,
    required this.targetSoc,
    required this.stationPowerKw,
  });

  factory ChargingEstimate.fromJson(Map<String, dynamic> json) {
    return ChargingEstimate(
      estimatedMinutes: json['estimated_minutes'] as int,
      estimatedCostNtd: (json['estimated_cost_ntd'] as num).toDouble(),
      estimatedEnergyKwh: (json['estimated_energy_kwh'] as num).toDouble(),
      startSoc: json['start_soc'] as int,
      targetSoc: json['target_soc'] as int,
      stationPowerKw: (json['station_power_kw'] as num).toDouble(),
    );
  }
}
