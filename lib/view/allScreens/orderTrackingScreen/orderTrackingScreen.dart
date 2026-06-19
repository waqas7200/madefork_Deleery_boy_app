import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../controller/orderTrackingController/orderTrackingController.dart';
import 'package:madefork_delevery_boy/view/utils/appResponsive/appResponsive.dart';
import 'package:madefork_delevery_boy/view/utils/appcolors/appcolors.dart';
import '../../components/custombuton/custombutton.dart';

class OrderTrackingScreen extends StatelessWidget {
  OrderTrackingScreen({super.key});

  final OrderTrackingController controller = Get.put(OrderTrackingController());

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Track Order"),
        backgroundColor: AppColor.backgroundBlue,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.orderData.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.currentPosition.value == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 10),
                Text("Fetching your location..."),
              ],
            ),
          );
        }

        final actionData = controller.getNextStatusAction();

        return Stack(
          children: [
            // --- Google Maps (Commented out for now, to be used later) ---
            // GoogleMap(
            //   initialCameraPosition: CameraPosition(
            //     target: controller.currentPosition.value != null
            //         ? LatLng(controller.currentPosition.value!.latitude, controller.currentPosition.value!.longitude)
            //         : const LatLng(0, 0),
            //     zoom: 15,
            //   ),
            //   myLocationEnabled: true,
            //   markers: controller.markers.toSet(),
            //   polylines: controller.polylines.toSet(),
            //   onMapCreated: (GoogleMapController mapController) {
            //     controller.mapController.value = mapController;
            //   },
            // ),

            // --- Flutter Map (OSM) ---
            FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: controller.currentPosition.value != null
                    ? LatLng(controller.currentPosition.value!.latitude, controller.currentPosition.value!.longitude)
                    : const LatLng(0, 0),
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.madefork_delevery_boy',
                ),
                PolylineLayer(
                  polylines: [
                    if (controller.routePoints.isNotEmpty)
                      Polyline(
                        points: controller.routePoints.toList(),
                        strokeWidth: 4.0,
                        color: Colors.blue.withOpacity(0.8),
                      ),
                  ],
                ),
                MarkerLayer(
                  markers: controller.markers.toList(),
                ),
              ],
            ),

            // Search Bar & Results
            Positioned(
              top: 10,
              left: 15,
              right: 15,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: controller.searchController,
                            decoration: const InputDecoration(
                              hintText: 'Search destination...',
                              border: InputBorder.none,
                            ),
                            onSubmitted: (value) => controller.searchLocation(value),
                          ),
                        ),
                        Obx(() {
                          if (controller.generalDestination.value != null || controller.searchController.text.isNotEmpty) {
                            return IconButton(
                              icon: const Icon(Icons.clear, color: Colors.red),
                              onPressed: () => controller.clearGeneralRoute(),
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                      ],
                    ),
                  ),
                  if (controller.isSearching.value)
                     const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),
                  if (controller.searchResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
                      ),
                      constraints: BoxConstraints(maxHeight: APPResponsive.height(30)),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: controller.searchResults.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final place = controller.searchResults[index];
                          return ListTile(
                            leading: const Icon(Icons.location_on, color: Colors.red),
                            title: Text(place['display_name'], maxLines: 2, overflow: TextOverflow.ellipsis),
                            onTap: () => controller.setDestinationAndRoute(place),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            // Floating Panel at the bottom (Only show if there is an active order)
            if (controller.orderData.isNotEmpty)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(APPResponsive.width(5)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle line
                      Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      SizedBox(height: APPResponsive.height(2)),

                      // Restaurant Info
                      _buildInfoRow(
                        Icons.store,
                        "Pickup",
                        controller.orderData['restaurant_name'] ?? 'Restaurant',
                        "Call Restaurant",
                        () => controller.makePhoneCall(controller.orderData['restaurant_phone'] ?? '000000000'),
                      ),
                      const Divider(height: 30),

                      // Customer Info
                      _buildInfoRow(
                        Icons.person,
                        "Drop-off",
                        "Customer", // Replace with customer name if available
                        "Call Customer",
                        () => controller.makePhoneCall(controller.orderData['customer_phone'] ?? '000000000'),
                      ),
                      const Divider(height: 30),

                      // Amount
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total Collect",
                            style: TextStyle(
                              fontSize: APPResponsive.fs(4.5, min: 16, max: 18),
                              color: Colors.grey.shade700,
                            ),
                          ),
                          Text(
                            "Rs. ${controller.orderData['total_amount'] ?? 0}",
                            style: TextStyle(
                              fontSize: APPResponsive.fs(5, min: 18, max: 20),
                              fontWeight: FontWeight.bold,
                              color: AppColor.backgroundYellow,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: APPResponsive.height(3)),

                      // Action Button
                      CustomButton(
                        text: actionData['text']!,
                        isLoading: controller.isLoading.value,
                        onPressed: actionData['status'] == 'completed'
                            ? () {}
                            : () => controller.updateOrderStatus(actionData['status']!),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String name, String callText, VoidCallback onCall) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(APPResponsive.width(3)),
          decoration: BoxDecoration(
            color: AppColor.backgroundBlue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColor.backgroundBlue),
        ),
        SizedBox(width: APPResponsive.width(3)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey, fontSize: APPResponsive.fs(3.5, min: 12, max: 14)),
              ),
              Text(
                name,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: APPResponsive.fs(4.5, min: 16, max: 18)),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: onCall,
          icon: Icon(Icons.call, size: 16, color: Colors.green),
          label: Text(callText, style: TextStyle(color: Colors.green)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.green),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ],
    );
  }
}
