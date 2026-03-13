enum ConnectorType { ccs2, type2, chademo }

enum StationStatus { available, busy, offline, maintenance }

class ChargingStation {
  final String id;
  final String name;
  final String operator;
  final double latitude;
  final double longitude;
  final String address;
  final int totalPorts;
  final int availablePorts;
  final StationStatus status;
  final double powerKw;
  final double pricePerKwh;
  final ConnectorType connectorType;
  final int estimatedWaitMinutes;
  final double distanceKm;
  final String? imageUrl;
  final List<String> amenities;
  final DateTime? lastUpdated;

  const ChargingStation({
    required this.id,
    required this.name,
    required this.operator,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.totalPorts,
    required this.availablePorts,
    required this.status,
    required this.powerKw,
    required this.pricePerKwh,
    required this.connectorType,
    this.estimatedWaitMinutes = 0,
    this.distanceKm = 0.0,
    this.imageUrl,
    this.amenities = const [],
    this.lastUpdated,
  });

  factory ChargingStation.fromJson(Map<String, dynamic> json) {
    return ChargingStation(
      id: json['id'] as String,
      name: json['name'] as String,
      operator: json['operator'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      totalPorts: json['total_ports'] as int,
      availablePorts: json['available_ports'] as int,
      status: StationStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => StationStatus.offline,
      ),
      powerKw: (json['power_kw'] as num).toDouble(),
      pricePerKwh: (json['price_per_kwh'] as num).toDouble(),
      connectorType: ConnectorType.values.firstWhere(
        (e) => e.name == json['connector_type'],
        orElse: () => ConnectorType.ccs2,
      ),
      estimatedWaitMinutes: json['estimated_wait_minutes'] as int? ?? 0,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image_url'] as String?,
      amenities: (json['amenities'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'operator': operator,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'total_ports': totalPorts,
        'available_ports': availablePorts,
        'status': status.name,
        'power_kw': powerKw,
        'price_per_kwh': pricePerKwh,
        'connector_type': connectorType.name,
        'estimated_wait_minutes': estimatedWaitMinutes,
        'distance_km': distanceKm,
        if (imageUrl != null) 'image_url': imageUrl,
        'amenities': amenities,
        if (lastUpdated != null) 'last_updated': lastUpdated!.toIso8601String(),
      };

  ChargingStation copyWith({
    String? id,
    String? name,
    String? operator,
    double? latitude,
    double? longitude,
    String? address,
    int? totalPorts,
    int? availablePorts,
    StationStatus? status,
    double? powerKw,
    double? pricePerKwh,
    ConnectorType? connectorType,
    int? estimatedWaitMinutes,
    double? distanceKm,
    String? imageUrl,
    List<String>? amenities,
    DateTime? lastUpdated,
  }) {
    return ChargingStation(
      id: id ?? this.id,
      name: name ?? this.name,
      operator: operator ?? this.operator,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      totalPorts: totalPorts ?? this.totalPorts,
      availablePorts: availablePorts ?? this.availablePorts,
      status: status ?? this.status,
      powerKw: powerKw ?? this.powerKw,
      pricePerKwh: pricePerKwh ?? this.pricePerKwh,
      connectorType: connectorType ?? this.connectorType,
      estimatedWaitMinutes: estimatedWaitMinutes ?? this.estimatedWaitMinutes,
      distanceKm: distanceKm ?? this.distanceKm,
      imageUrl: imageUrl ?? this.imageUrl,
      amenities: amenities ?? this.amenities,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class QueuePrediction {
  final String stationId;
  final DateTime predictedAt;
  final List<QueueTimeSlot> slots;

  const QueuePrediction({
    required this.stationId,
    required this.predictedAt,
    required this.slots,
  });

  factory QueuePrediction.fromJson(Map<String, dynamic> json) {
    return QueuePrediction(
      stationId: json['station_id'] as String,
      predictedAt: DateTime.parse(json['predicted_at'] as String),
      slots: (json['slots'] as List<dynamic>)
          .map((e) => QueueTimeSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'station_id': stationId,
        'predicted_at': predictedAt.toIso8601String(),
        'slots': slots.map((s) => s.toJson()).toList(),
      };
}

class QueueTimeSlot {
  final DateTime time;
  final int estimatedWaitMinutes;
  final int predictedAvailablePorts;
  final double confidence;

  const QueueTimeSlot({
    required this.time,
    required this.estimatedWaitMinutes,
    required this.predictedAvailablePorts,
    this.confidence = 0.0,
  });

  factory QueueTimeSlot.fromJson(Map<String, dynamic> json) {
    return QueueTimeSlot(
      time: DateTime.parse(json['time'] as String),
      estimatedWaitMinutes: json['estimated_wait_minutes'] as int,
      predictedAvailablePorts: json['predicted_available_ports'] as int,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'estimated_wait_minutes': estimatedWaitMinutes,
        'predicted_available_ports': predictedAvailablePorts,
        'confidence': confidence,
      };
}
