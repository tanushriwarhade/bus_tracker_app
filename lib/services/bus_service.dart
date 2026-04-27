import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bus_model.dart';

class BusService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();

  List<BusModel> _buses = [];
  List<RouteModel> _routes = [];
  BusModel? _selectedBus;
  bool _isLoading = false;
  StreamSubscription? _busSubscription;
  Timer? _mockGpsTimer;

  List<BusModel> get buses => _buses;
  List<RouteModel> get routes => _routes;
  BusModel? get selectedBus => _selectedBus;
  bool get isLoading => _isLoading;

  // Mock bus data for demo/testing
  static final List<Map<String, dynamic>> _mockBuses = [
    {
      'id': 'bus_001',
      'routeId': 'route_01',
      'busNumber': 'BT-101',
      'driverName': 'Rajesh Kumar',
      'latitude': 12.9716,
      'longitude': 77.5946,
      'speed': 35.0,
      'status': 'onRoute',
      'passengerCount': 28,
      'capacity': 40,
      'nextStop': 'MG Road',
      'etaMinutes': 4,
    },
    {
      'id': 'bus_002',
      'routeId': 'route_02',
      'busNumber': 'BT-202',
      'driverName': 'Priya Sharma',
      'latitude': 12.9352,
      'longitude': 77.6245,
      'speed': 0.0,
      'status': 'atStop',
      'passengerCount': 15,
      'capacity': 40,
      'nextStop': 'Koramangala',
      'etaMinutes': 0,
    },
    {
      'id': 'bus_003',
      'routeId': 'route_01',
      'busNumber': 'BT-303',
      'driverName': 'Mohammed Ali',
      'latitude': 12.9542,
      'longitude': 77.5012,
      'speed': 42.0,
      'status': 'onRoute',
      'passengerCount': 37,
      'capacity': 40,
      'nextStop': 'Electronic City',
      'etaMinutes': 8,
    },
    {
      'id': 'bus_004',
      'routeId': 'route_03',
      'busNumber': 'BT-404',
      'driverName': 'Ananya Patel',
      'latitude': 13.0011,
      'longitude': 77.5510,
      'speed': 18.0,
      'status': 'delayed',
      'passengerCount': 32,
      'capacity': 40,
      'nextStop': 'Hebbal',
      'etaMinutes': 12,
    },
  ];

  // Initialize and seed Firestore with mock data
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _seedMockData();
      _startListeningToBuses();
      _startMockGpsSimulation();
    } catch (e) {
      debugPrint('BusService init error: $e');
      _loadMockBusesLocally();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _loadMockBusesLocally() {
    _buses = _mockBuses.map((data) => _busFromMap(data)).toList();
  }

  BusModel _busFromMap(Map<String, dynamic> data) {
    return BusModel(
      id: data['id'],
      routeId: data['routeId'],
      busNumber: data['busNumber'],
      driverName: data['driverName'],
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      speed: (data['speed'] as num).toDouble(),
      status: BusStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => BusStatus.onRoute,
      ),
      passengerCount: data['passengerCount'],
      capacity: data['capacity'],
      lastUpdated: DateTime.now(),
      nextStop: data['nextStop'],
      etaMinutes: data['etaMinutes'],
    );
  }

  Future<void> _seedMockData() async {
    final batch = _firestore.batch();

    for (final busData in _mockBuses) {
      final ref = _firestore.collection('buses').doc(busData['id']);
      final snapshot = await ref.get();
      if (!snapshot.exists) {
        batch.set(ref, {
          ...busData,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
    }

    await batch.commit();
  }

  void _startListeningToBuses() {
    _busSubscription = _firestore
        .collection('buses')
        .where('status', whereNotIn: ['offline'])
        .snapshots()
        .listen((snapshot) {
          _buses = snapshot.docs.map(BusModel.fromFirestore).toList();
          notifyListeners();
        }, onError: (e) {
          debugPrint('Firestore stream error: $e');
          _loadMockBusesLocally();
          notifyListeners();
        });
  }

  // Simulate real-time GPS movement
  void _startMockGpsSimulation() {
    _mockGpsTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_buses.isEmpty) return;

      for (int i = 0; i < _buses.length; i++) {
        final bus = _buses[i];
        if (bus.status == BusStatus.offline || bus.status == BusStatus.atStop) {
          continue;
        }

        final deltaLat = (_random.nextDouble() - 0.5) * 0.002;
        final deltaLng = (_random.nextDouble() - 0.5) * 0.002;
        final newSpeed = (bus.speed + (_random.nextDouble() - 0.5) * 10)
            .clamp(15.0, 60.0);
        final newPassengers = (bus.passengerCount +
                (_random.nextInt(5) - 2))
            .clamp(0, bus.capacity);

        final updatedBus = bus.copyWith(
          latitude: bus.latitude + deltaLat,
          longitude: bus.longitude + deltaLng,
          speed: newSpeed,
          passengerCount: newPassengers,
          lastUpdated: DateTime.now(),
          etaMinutes: (bus.etaMinutes ?? 5) > 0
              ? (bus.etaMinutes! - 1)
              : _random.nextInt(15) + 2,
        );

        _buses[i] = updatedBus;

        // Update Firestore
        _firestore.collection('buses').doc(bus.id).update({
          'latitude': updatedBus.latitude,
          'longitude': updatedBus.longitude,
          'speed': updatedBus.speed,
          'passengerCount': updatedBus.passengerCount,
          'lastUpdated': FieldValue.serverTimestamp(),
          'etaMinutes': updatedBus.etaMinutes,
        }).catchError((_) {}); // Silent fail if offline
      }

      notifyListeners();
    });
  }

  void selectBus(BusModel bus) {
    _selectedBus = bus;
    notifyListeners();
  }

  void clearSelection() {
    _selectedBus = null;
    notifyListeners();
  }

  List<BusModel> getBusesByRoute(String routeId) {
    return _buses.where((b) => b.routeId == routeId).toList();
  }

  @override
  void dispose() {
    _busSubscription?.cancel();
    _mockGpsTimer?.cancel();
    super.dispose();
  }
}
