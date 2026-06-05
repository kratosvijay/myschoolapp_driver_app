import 'dart:async';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:school_core/school_core.dart';

class GpsTrackingController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final LocationService _locationService = Get.find<LocationService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  final RxBool isRouteActive = false.obs;
  final RxBool isLoading = true.obs;
  final Rxn<Vehicle> allocatedVehicle = Rxn<Vehicle>();
  final Rxn<Position> currentPosition = Rxn<Position>();

  StreamSubscription<Position>? _positionSubscription;

  @override
  void onInit() {
    super.onInit();
    fetchAllocatedVehicle();
  }

  @override
  void onClose() {
    stopRoute();
    super.onClose();
  }

  Future<void> fetchAllocatedVehicle() async {
    final driverId = _authService.currentUser.value?.id;
    final schoolId = _authService.schoolId;
    if (driverId == null || schoolId == null) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      final query = await FirebaseFirestore.instance
          .collection('vehicles')
          .where('schoolId', isEqualTo: schoolId)
          .where('driverId', isEqualTo: driverId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        allocatedVehicle.value = Vehicle.fromMap(query.docs.first.data(), query.docs.first.id);
      } else {
        // Mock fallback vehicle allocation for driver
        allocatedVehicle.value = Vehicle(
          id: 'bus_route_12',
          schoolId: schoolId,
          vehicleNumber: 'TN-01-AX-1234',
          driverId: driverId,
          capacity: 40,
          routeId: 'Route 12 - Kovilpatti',
        );
      }
    } catch (e) {
      Get.log("Error fetching driver vehicle: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> startRoute() async {
    final veh = allocatedVehicle.value;
    if (veh == null) {
      Get.snackbar("Error", "No vehicle allocated to this driver.");
      return;
    }

    final hasPermission = await _locationService.checkPermissions();
    if (!hasPermission) return;

    try {
      isRouteActive.value = true;
      
      // Update vehicle location status to active in Firestore
      await _updateFirestoreLocation(
        latitude: 13.0827, // Initial seed
        longitude: 80.2707,
        bearing: 0.0,
        speed: 0.0,
        isActive: true,
      );

      // Start listening to geolocator location stream
      _positionSubscription = _locationService.getLocationStream().listen((Position position) async {
        currentPosition.value = position;
        
        await _updateFirestoreLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          bearing: position.heading,
          speed: position.speed,
          isActive: true,
        );
      }, onError: (e) {
        Get.log("GPS stream error: $e");
        stopRoute();
      });

      Get.snackbar("Route Started", "Live location streaming is now active.");
    } catch (e) {
      isRouteActive.value = false;
      Get.snackbar("Error", "Failed to start route: $e");
    }
  }

  Future<void> stopRoute() async {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    isRouteActive.value = false;
    currentPosition.value = null;

    final veh = allocatedVehicle.value;
    if (veh != null) {
      try {
        // Set vehicle locations state as inactive
        await _firestoreService.updateDocument(
          collection: 'vehicle_locations',
          id: veh.id,
          data: {
            'isActive': false,
            'lastUpdated': FieldValue.serverTimestamp(),
          },
        );
        Get.snackbar("Route Stopped", "Live location streaming is now offline.");
      } catch (e) {
        Get.log("Error updating location status: $e");
      }
    }
  }

  Future<void> _updateFirestoreLocation({
    required double latitude,
    required double longitude,
    required double bearing,
    required double speed,
    required bool isActive,
  }) async {
    final veh = allocatedVehicle.value;
    if (veh == null) return;

    final updateData = {
      'schoolId': veh.schoolId,
      'latitude': latitude,
      'longitude': longitude,
      'bearing': bearing,
      'speed': speed,
      'isActive': isActive,
      'lastUpdated': FieldValue.serverTimestamp(),
    };

    await _firestoreService.createDocument(
      collection: 'vehicle_locations',
      id: veh.id,
      data: updateData,
    );
  }
}
