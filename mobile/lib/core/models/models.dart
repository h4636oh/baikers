class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class AuthResponse {
  const AuthResponse({required this.accessToken, required this.user});

  final String accessToken;
  final UserModel user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class SessionModel {
  const SessionModel({
    required this.id,
    required this.joinCode,
    required this.leaderId,
    required this.status,
  });

  final String id;
  final String joinCode;
  final String leaderId;
  final String status;

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'] as String,
      joinCode: json['join_code'] as String,
      leaderId: json['leader_id'] as String,
      status: json['status'] as String,
    );
  }
}

class MemberModel {
  const MemberModel({
    required this.userId,
    required this.displayName,
    required this.role,
    required this.connectionStatus,
    this.avatarUrl,
    this.lat,
    this.lng,
    this.heading,
  });

  final String userId;
  final String displayName;
  final String role;
  final String connectionStatus;
  final String? avatarUrl;
  final double? lat;
  final double? lng;
  final double? heading;

  MemberModel copyWith({
    String? connectionStatus,
    double? lat,
    double? lng,
    double? heading,
  }) {
    return MemberModel(
      userId: userId,
      displayName: displayName,
      role: role,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      avatarUrl: avatarUrl,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      heading: heading ?? this.heading,
    );
  }

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      userId: json['user_id'] as String,
      displayName: json['display_name'] as String,
      role: json['role'] as String,
      connectionStatus: json['connection_status'] as String,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class RouteModel {
  const RouteModel({
    required this.polyline,
    required this.maneuvers,
    required this.boundingBox,
    this.distance = 0,
    this.duration = 0,
  });

  final String polyline;
  final List<ManeuverModel> maneuvers;
  final Map<String, double> boundingBox;
  final double distance;
  final double duration;

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    return RouteModel(
      polyline: json['polyline'] as String? ?? '',
      maneuvers: (json['maneuvers'] as List<dynamic>? ?? [])
          .map((e) => ManeuverModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      boundingBox: (json['bounding_box'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      distance: (json['distance'] as num?)?.toDouble() ?? 0,
      duration: (json['duration'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'polyline': polyline,
        'maneuvers': maneuvers.map((m) => m.toJson()).toList(),
        'bounding_box': boundingBox,
        'distance': distance,
        'duration': duration,
      };
}

class ManeuverModel {
  const ManeuverModel({
    required this.lat,
    required this.lng,
    required this.instruction,
    required this.distance,
    this.type,
    this.modifier,
  });

  final double lat;
  final double lng;
  final String instruction;
  final double distance;
  final String? type;
  final String? modifier;

  factory ManeuverModel.fromJson(Map<String, dynamic> json) {
    return ManeuverModel(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      instruction: json['instruction'] as String,
      distance: (json['distance'] as num?)?.toDouble() ?? 0,
      type: json['type'] as String?,
      modifier: json['modifier'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        'instruction': instruction,
        'distance': distance,
        'type': type,
        'modifier': modifier,
      };
}

class AlertEvent {
  const AlertEvent({
    required this.alertType,
    required this.senderName,
    required this.senderId,
  });

  final String alertType;
  final String senderName;
  final String senderId;

  factory AlertEvent.fromJson(Map<String, dynamic> json) {
    return AlertEvent(
      alertType: json['alert_type'] as String,
      senderName: json['sender_name'] as String? ?? 'Rider',
      senderId: json['sender_id'] as String,
    );
  }
}
