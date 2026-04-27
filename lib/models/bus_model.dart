import 'package:cloud_firestore/cloud_firestore.dart';

enum BusStatus { onRoute, atStop, delayed, offline }

class BusModel {
  final String id;
  final String routeId;
  final String busNumber;
  final String driverName;
  final double latitude;
  final double longitude;
  final double speed;
  final BusStatus status;
  final int passengerCount;
  final int capacity;
  final DateTime lastUpdated;
  final String? nextStop;
  final int? etaMinutes;

  const BusModel({
    required this.id,
    required this.routeId,
    required this.busNumber,
    required this.driverName,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.status,
    required this.passengerCount,
    required this.capacity,
    required this.lastUpdated,
    this.nextStop,
    this.etaMinutes,
  });

  factory BusModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BusModel(
      id: doc.id,
      routeId: data['routeId'] ?? '',
      busNumber: data['busNumber'] ?? '',
      driverName: data['driverName'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      speed: (data['speed'] ?? 0.0).toDouble(),
      status: BusStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => BusStatus.offline,
      ),
      passengerCount: data['passengerCount'] ?? 0,
      capacity: data['capacity'] ?? 40,
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      nextStop: data['nextStop'],
      etaMinutes: data['etaMinutes'],
    );
  }

  Map<String, dynamic> toMap() => {
    'routeId': routeId,
    'busNumber': busNumber,
    'driverName': driverName,
    'latitude': latitude,
    'longitude': longitude,
    'speed': speed,
    'status': status.name,
    'passengerCount': passengerCount,
    'capacity': capacity,
    'lastUpdated': Timestamp.fromDate(lastUpdated),
    'nextStop': nextStop,
    'etaMinutes': etaMinutes,
  };

  double get occupancyPercent => passengerCount / capacity;

  BusModel copyWith({
    double? latitude,
    double? longitude,
    double? speed,
    BusStatus? status,
    int? passengerCount,
    DateTime? lastUpdated,
    String? nextStop,
    int? etaMinutes,
  }) {
    return BusModel(
      id: id,
      routeId: routeId,
      busNumber: busNumber,
      driverName: driverName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      speed: speed ?? this.speed,
      status: status ?? this.status,
      passengerCount: passengerCount ?? this.passengerCount,
      capacity: capacity,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      nextStop: nextStop ?? this.nextStop,
      etaMinutes: etaMinutes ?? this.etaMinutes,
    );
  }
}

class RouteModel {
  final String id;
  final String name;
  final String description;
  final List<StopModel> stops;
  final String color;
  final bool isActive;

  const RouteModel({
    required this.id,
    required this.name,
    required this.description,
    required this.stops,
    required this.color,
    required this.isActive,
  });

  factory RouteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final stopsList = (data['stops'] as List<dynamic>? ?? [])
        .map((s) => StopModel.fromMap(s as Map<String, dynamic>))
        .toList();

    return RouteModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      stops: stopsList,
      color: data['color'] ?? '#1A73E8',
      isActive: data['isActive'] ?? true,
    );
  }
}

class StopModel {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int order;
  final String? landmark;

  const StopModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.order,
    this.landmark,
  });

  factory StopModel.fromMap(Map<String, dynamic> map) => StopModel(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    latitude: (map['latitude'] ?? 0.0).toDouble(),
    longitude: (map['longitude'] ?? 0.0).toDouble(),
    order: map['order'] ?? 0,
    landmark: map['landmark'],
  );
}
