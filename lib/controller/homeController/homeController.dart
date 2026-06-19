import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../service/supabseService.dart';
import '../../view/components/customSnackbar/customSnackbar.dart';
import '../../view/components/customDialog/orderRequestDialog.dart';
import 'package:geolocator/geolocator.dart';
import '../botomNavigtioncontroller/bottomNavigatincontrller.dart';
import '../orderTrackingController/orderTrackingController.dart';

class HomeController extends GetxController {
  final supabase = SupabaseService.client;
  
  var isOnline = false.obs;
  var isLoading = false.obs;
  var todayEarnings = 0.0.obs;
  var totalDeliveries = 0.obs;
  var activeOrders = <Map<String, dynamic>>[].obs;

  RealtimeChannel? _ordersSubscription;

  @override
  void onInit() {
    super.onInit();
    _fetchProfileStatus();
    _fetchTodayStats();
    _fetchActiveOrders();
  }

  @override
  void onClose() {
    _ordersSubscription?.unsubscribe();
    super.onClose();
  }

  void _fetchProfileStatus() async {
    try {
      isLoading.value = true;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase
          .from('delivery_boys')
          .select('is_online')
          .eq('user_id', user.id)
          .maybeSingle();

      if (profile != null) {
        isOnline.value = profile['is_online'] ?? false;
        if (isOnline.value) {
          _listenToNewOrders();
        }
      }
    } catch (e) {
      print("Error fetching profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _fetchTodayStats() async {
    // Placeholder for fetching today's earnings and deliveries
    // This will query the delivery_orders table for completed orders today
    todayEarnings.value = 0.0;
    totalDeliveries.value = 0;
  }

  void _fetchActiveOrders() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      final boyId = await _getDeliveryBoyId(user.id);
      
      if (boyId != null) {
        final response = await supabase
            .from('delivery_orders')
            .select()
            .eq('delivery_boy_id', boyId)
            .inFilter('status', ['accepted', 'reached_restaurant', 'picked_up']);

        activeOrders.value = List<Map<String, dynamic>>.from(response);
      }
    } catch (e) {
      print("Error fetching active orders: $e");
    }
  }

  void toggleOnlineStatus(bool value) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      isOnline.value = value;
      await supabase
          .from('delivery_boys')
          .update({'is_online': value})
          .eq('user_id', user.id);

      if (value) {
        _listenToNewOrders();
        CustomSnackbar.showSuccess(title: "Online", message: "You are now receiving orders.");
      } else {
        _ordersSubscription?.unsubscribe();
        CustomSnackbar.showWarning(title: "Offline", message: "You will not receive new orders.");
      }
    } catch (e) {
      isOnline.value = !value; // Revert on failure
      CustomSnackbar.showError(title: "Error", message: e.toString());
    }
  }

  void _listenToNewOrders() {
    _ordersSubscription?.unsubscribe();
    _ordersSubscription = supabase
        .channel('public:delivery_orders')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'delivery_orders',
          callback: (payload) {
            print("\n+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
            print("🚀 [REALTIME EVENT] ANY EVENT ON DELIVERY_ORDERS TABLE!");
            print("Event Type: ${payload.eventType}");
            print("Payload: ${payload.newRecord}");
            print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n");
            final newOrder = payload.newRecord;
            if (newOrder != null && newOrder['status'] == 'broadcast') {
               _checkDistanceAndShowDialog(newOrder);
            }
          },
        )
        .subscribe();
  }

  void _checkDistanceAndShowDialog(Map<String, dynamic> orderData) async {
    try {
      // 1. Get current location (requires location permissions, assuming already granted in app)
      Position currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      // 2. Get restaurant location
      double? pickupLat = (orderData['pickup_latitude'] as num?)?.toDouble();
      double? pickupLng = (orderData['pickup_longitude'] as num?)?.toDouble();

      if (pickupLat == null || pickupLng == null) {
        // If no location data in order, just show it
        _showOrderRequestDialog(orderData);
        return;
      }

      // 3. Calculate distance in meters
      double distanceInMeters = Geolocator.distanceBetween(
        currentPosition.latitude,
        currentPosition.longitude,
        pickupLat,
        pickupLng,
      );

      print("\n+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("=============================================================================");
      print("📏 [DISTANCE CHECK] Rider Lat: ${currentPosition.latitude}, Lng: ${currentPosition.longitude}");
      print("📏 [DISTANCE CHECK] Restaurant Lat: $pickupLat, Lng: $pickupLng");
      print("📏 [DISTANCE CHECK] Distance from restaurant: $distanceInMeters meters");
      print("=============================================================================");

      // 4. If within 10 km (10000 meters)
      if (distanceInMeters <= 10000) {
        print("✅ [DISTANCE OK] Showing Order Request Dialog");
        print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n");
        _showOrderRequestDialog(orderData);
      } else {
        print("❌ [DISTANCE FAILED] Distance is greater than 10km.");
        print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n");
      }
    } catch (e) {
      print("\n+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("🚨 [ERROR] Error in _checkDistanceAndShowDialog: $e");
      print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n");
    }
  }

  Future<String?> _getDeliveryBoyId(String userId) async {
    final res = await supabase.from('delivery_boys').select('id').eq('user_id', userId).maybeSingle();
    return res?['id'] as String?;
  }

  void _showOrderRequestDialog(Map<String, dynamic> orderData) {
    // Prevent showing multiple dialogs if one is already open
    if (Get.isDialogOpen ?? false) return;

    Get.dialog(
      OrderRequestDialog(
        orderData: orderData,
        onAccept: () => acceptOrder(orderData['id']),
        onReject: () => rejectOrder(orderData['id']),
      ),
      barrierDismissible: false,
    );
  }

  void acceptOrder(String deliveryOrderId) async {
    Get.back(); // Close dialog
    try {
      isLoading.value = true;
      final user = supabase.auth.currentUser;
      if (user == null) return;
      final boyId = await _getDeliveryBoyId(user.id);
      
      // Update with race-condition handling: only update if status is still broadcast
      final response = await supabase
          .from('delivery_orders')
          .update({'status': 'accepted', 'delivery_boy_id': boyId})
          .eq('id', deliveryOrderId)
          .eq('status', 'broadcast')
          .select();

      if (response.isNotEmpty) {
        CustomSnackbar.showSuccess(title: "Accepted", message: "Order accepted successfully.");
        // Set the active order in map
        Get.find<OrderTrackingController>().setActiveOrder(deliveryOrderId);
        // Switch to Map tab
        Get.find<NavController>().changeIndex(1);
        // Refresh active orders
        _fetchActiveOrders();
      } else {
        CustomSnackbar.showError(title: "Too Late", message: "Order was already accepted by another rider.");
      }
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: "Could not accept order: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void rejectOrder(String deliveryOrderId) {
    Get.back(); // Close dialog
    // No database update needed; other riders will still see the broadcast.
  }
}
