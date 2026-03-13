class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String? email;
  final String carModel;
  final double batteryCapacityKwh;
  final String connectorType;
  final bool linkedInVerified;
  final bool adPushEnabled;
  final bool chargingNotifyEnabled;
  final bool faultNotifyEnabled;
  final String language;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    this.email,
    required this.carModel,
    required this.batteryCapacityKwh,
    required this.connectorType,
    this.linkedInVerified = false,
    this.adPushEnabled = true,
    this.chargingNotifyEnabled = true,
    this.faultNotifyEnabled = true,
    this.language = 'zh_TW',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      carModel: json['car_model'] as String,
      batteryCapacityKwh:
          (json['battery_capacity_kwh'] as num).toDouble(),
      connectorType: json['connector_type'] as String,
      linkedInVerified: json['linkedin_verified'] as bool? ?? false,
      adPushEnabled: json['ad_push_enabled'] as bool? ?? true,
      chargingNotifyEnabled:
          json['charging_notify_enabled'] as bool? ?? true,
      faultNotifyEnabled: json['fault_notify_enabled'] as bool? ?? true,
      language: json['language'] as String? ?? 'zh_TW',
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        if (email != null) 'email': email,
        'car_model': carModel,
        'battery_capacity_kwh': batteryCapacityKwh,
        'connector_type': connectorType,
        'linkedin_verified': linkedInVerified,
        'ad_push_enabled': adPushEnabled,
        'charging_notify_enabled': chargingNotifyEnabled,
        'fault_notify_enabled': faultNotifyEnabled,
        'language': language,
      };

  UserModel copyWith({
    String? uid,
    String? name,
    String? phone,
    String? email,
    String? carModel,
    double? batteryCapacityKwh,
    String? connectorType,
    bool? linkedInVerified,
    bool? adPushEnabled,
    bool? chargingNotifyEnabled,
    bool? faultNotifyEnabled,
    String? language,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      carModel: carModel ?? this.carModel,
      batteryCapacityKwh: batteryCapacityKwh ?? this.batteryCapacityKwh,
      connectorType: connectorType ?? this.connectorType,
      linkedInVerified: linkedInVerified ?? this.linkedInVerified,
      adPushEnabled: adPushEnabled ?? this.adPushEnabled,
      chargingNotifyEnabled:
          chargingNotifyEnabled ?? this.chargingNotifyEnabled,
      faultNotifyEnabled: faultNotifyEnabled ?? this.faultNotifyEnabled,
      language: language ?? this.language,
    );
  }
}
