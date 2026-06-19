import 'dart:async';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart'; // Added for Icon
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../service/supabseService.dart';
import '../../view/components/customSnackbar/customSnackbar.dart';
import '../botomNavigtioncontroller/bottomNavigatincontrller.dart';

class OrderTrackingController extends GetxController {
  final supabase = SupabaseService.client;
  
  // Maps and Tracking
  var currentPosition = Rxn<Position>();
  // --- Google Maps Variables (Commented out) ---
  // var mapController = Rxn<GoogleMapController>();
  // var markers = <Marker>{}.obs;
  // var polylines = <Polyline>{}.obs;

  // --- Flutter Map Variables ---
  var mapController = MapController();
  var markers = <Marker>[].obs;
  var routePoints = <LatLng>[].obs; // For drawing polylines

  // --- Search & General Routing Variables ---
  var searchResults = <Map<String, dynamic>>[].obs;
  var isSearching = false.obs;
  var isRouting = false.obs;
  var generalDestination = Rxn<LatLng>();
  TextEditingController searchController = TextEditingController();

  StreamSubscription<Position>? positionStream;

  // Order Details
  var deliveryOrderId = ''.obs;
  var orderData = RxMap<String, dynamic>({});
  var isLoading = false.obs;

  // Status mapping
  // 'accepted' -> 'reached_restaurant' -> 'picked_up' -> 'delivered'
  var currentStatus = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Set an immediate default location so the map renders instantly without any loading screen
    currentPosition.value = Position(
      latitude: 33.6844, // Islamabad default
      longitude: 73.0479,
      timestamp: DateTime.now(),
      accuracy: 0.0,
      altitude: 0.0,
      heading: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
      altitudeAccuracy: 0.0,
      headingAccuracy: 0.0,
    );
    _initLocationTracking(); // Start fetching real location in background
  }

  // Method to set an active order (called from HomeController)
  Future<void> setActiveOrder(String orderId) async {
    deliveryOrderId.value = orderId;
    await _fetchOrderDetails();
  }

  // Optional: clear active order
  void clearActiveOrder() {
    deliveryOrderId.value = '';
    orderData.clear();
    currentStatus.value = '';
    routePoints.clear();
    generalDestination.value = null;
    searchController.clear();
    _updateMap(currentPosition.value); // Re-render map without order markers
  }

  @override
  void onClose() {
    positionStream?.cancel();
    super.onClose();
  }

  Future<void> _fetchOrderDetails() async {
    try {
      isLoading.value = true;
      final response = await supabase
          .from('delivery_orders')
          .select()
          .eq('id', deliveryOrderId.value)
          .maybeSingle();

      if (response != null) {
        orderData.value = response;
        currentStatus.value = response['status'] ?? 'accepted';
        if (currentPosition.value != null) {
          _updateMap(currentPosition.value!);
        }
      } else {
        CustomSnackbar.showError(title: "Error", message: "Order not found");
      }
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: "Failed to fetch order: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _initLocationTracking() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      CustomSnackbar.showWarning(title: "Location", message: "Please enable location services");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        CustomSnackbar.showError(title: "Location", message: "Location permissions are denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      CustomSnackbar.showError(title: "Location", message: "Location permissions are permanently denied");
      return;
    }

    // Get initial position
    try {
      final position = await Geolocator.getCurrentPosition(
        timeLimit: const Duration(seconds: 10),
      );
      currentPosition.value = position;
      _updateMap(position);
    } catch (e) {
      print("Could not fetch immediate live location: $e");
      // Map is already showing default location, just wait for stream to update it
    }

    // Start stream
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    ).listen((Position newPos) {
      currentPosition.value = newPos;
      _updateMap(newPos);
      _updateLocationInDatabase(newPos);
    });
  }

  void _updateMap(Position? pos) {
    if (pos == null) return;

    // --- Google Maps Logic (Commented out) ---
    // if (mapController.value != null) {
    //   mapController.value!.animateCamera(
    //     CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)),
    //   );
    // }
    
    // markers.clear();
    // markers.add(
    //   Marker(
    //     markerId: MarkerId('delivery_boy'),
    //     position: LatLng(pos.latitude, pos.longitude),
    //     infoWindow: InfoWindow(title: "You are here"),
    //   ),
    // );
    // ... rest of google maps marker logic ...

    // --- Flutter Map Logic ---
    try {
      mapController.move(LatLng(pos.latitude, pos.longitude), 15.0);
    } catch (e) {
      // MapController throws if FlutterMap is not rendered yet. Safe to ignore.
    }

    markers.clear();
    // Delivery Boy Marker (Real-style Blue Dot)
    markers.add(
      Marker(
        point: LatLng(pos.latitude, pos.longitude),
        width: 24,
        height: 24,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.blue.shade600,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );

    // Add order markers only if we have an active order
    if (orderData.isNotEmpty) {
      double? pickLat = (orderData['pickup_latitude'] as num?)?.toDouble();
      double? pickLng = (orderData['pickup_longitude'] as num?)?.toDouble();
      double? dropLat = (orderData['dropoff_latitude'] as num?)?.toDouble();
      double? dropLng = (orderData['dropoff_longitude'] as num?)?.toDouble();

      if (pickLat != null && pickLng != null) {
        markers.add(
          Marker(
            point: LatLng(pickLat, pickLng),
            width: 40,
            height: 40,
            child: const Icon(Icons.store, color: Colors.orange, size: 40),
          ),
        );
      }

      if (dropLat != null && dropLng != null) {
        markers.add(
          Marker(
            point: LatLng(dropLat, dropLng),
            width: 40,
            height: 40,
            child: const Icon(Icons.person_pin_circle, color: Colors.green, size: 40),
          ),
        );
      }
      
      // Auto-fetch route from rider to pickup, or pickup to dropoff based on status
      if (routePoints.isEmpty && pickLat != null && pickLng != null) {
        if (currentStatus.value == 'accepted') {
          getRoute(LatLng(pos.latitude, pos.longitude), LatLng(pickLat, pickLng));
        } else if (currentStatus.value == 'picked_up' && dropLat != null && dropLng != null) {
          getRoute(LatLng(pos.latitude, pos.longitude), LatLng(dropLat, dropLng));
        }
      }
    }

    // Add marker for general destination if any
    if (generalDestination.value != null) {
      markers.add(
        Marker(
          point: generalDestination.value!,
          width: 40,
          height: 40,
          child: const Icon(Icons.location_on, color: Colors.red, size: 40),
        ),
      );
    }
  }

  Future<void> _updateLocationInDatabase(Position pos) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      await supabase
          .from('delivery_boys')
          .update({
            'latitude': pos.latitude,
            'longitude': pos.longitude,
          })
          .eq('user_id', user.id);
    } catch (e) {
      print("Failed to update location in DB: $e");
    }
  }

  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      CustomSnackbar.showError(title: "Error", message: "Could not launch phone dialer");
    }
  }

  void updateOrderStatus(String newStatus) async {
    try {
      isLoading.value = true;
      await supabase
          .from('delivery_orders')
          .update({'status': newStatus})
          .eq('id', deliveryOrderId.value);

      currentStatus.value = newStatus;
      CustomSnackbar.showSuccess(title: "Status Updated", message: "Order is now $newStatus");
      
      if (newStatus == 'delivered') {
        clearActiveOrder();
        // Return to home tab
        Get.find<NavController>().changeIndex(0);
      }
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: "Could not update status: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Returns the next status and button text based on current status
  Map<String, String> getNextStatusAction() {
    switch (currentStatus.value) {
      case 'accepted':
        return {'text': 'Reached Restaurant', 'status': 'reached_restaurant'};
      case 'reached_restaurant':
        return {'text': 'Picked Up Order', 'status': 'picked_up'};
      case 'picked_up':
        return {'text': 'Mark as Delivered', 'status': 'delivered'};
      default:
        return {'text': 'Completed', 'status': 'delivered'};
    }
  }

  // ==========================================
  // FREE SEARCH AND ROUTING (Nominatim & OSRM)
  // ==========================================

  // Search places using Nominatim API (OpenStreetMap)
  Future<void> searchLocation(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }
    try {
      isSearching.value = true;
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=5');
      final response = await http.get(url, headers: {'User-Agent': 'madefork_delevery_boy'});
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        searchResults.value = data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print("Search error: $e");
    } finally {
      isSearching.value = false;
    }
  }

  // Set destination from search and get route
  Future<void> setDestinationAndRoute(Map<String, dynamic> place) async {
    searchResults.clear(); // Close dropdown
    searchController.text = place['display_name'] ?? '';
    
    double lat = double.parse(place['lat'].toString());
    double lon = double.parse(place['lon'].toString());
    generalDestination.value = LatLng(lat, lon);
    
    if (currentPosition.value != null) {
      LatLng start = LatLng(currentPosition.value!.latitude, currentPosition.value!.longitude);
      await getRoute(start, generalDestination.value!);
      
      // Focus map to show both markers
      mapController.move(generalDestination.value!, 14.0);
      _updateMap(currentPosition.value!); // Re-render markers
    }
  }

  // Clear general route
  void clearGeneralRoute() {
    searchController.clear();
    searchResults.clear();
    generalDestination.value = null;
    routePoints.clear();
    _updateMap(currentPosition.value);
  }

  // Get polyline route using OSRM API
  Future<void> getRoute(LatLng start, LatLng end) async {
    try {
      isRouting.value = true;
      // OSRM requires coordinates in longitude,latitude format
      final url = Uri.parse('http://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?geometries=geojson');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final coordinates = data['routes'][0]['geometry']['coordinates'] as List;
          
          List<LatLng> points = coordinates.map((coord) {
            return LatLng(coord[1].toDouble(), coord[0].toDouble()); // OSRM gives lon, lat
          }).toList();
          
          routePoints.value = points;
        }
      }
    } catch (e) {
      print("Routing error: $e");
    } finally {
      isRouting.value = false;
    }
  }
}
