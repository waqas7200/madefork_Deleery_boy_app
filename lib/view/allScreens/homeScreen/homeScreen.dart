import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controller/homeController/homeController.dart';
import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';
import '../../../../controller/orderTrackingController/orderTrackingController.dart';
import '../../../../controller/botomNavigtioncontroller/bottomNavigatincontrller.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Dashboard",
          style: TextStyle(
            color: AppColor.backgroundBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Obx(() => Row(
            children: [
              Text(
                controller.isOnline.value ? "Online" : "Offline",
                style: TextStyle(
                  color: controller.isOnline.value ? Colors.green : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Switch(
                value: controller.isOnline.value,
                onChanged: controller.toggleOnlineStatus,
                activeColor: Colors.green,
                inactiveThumbColor: Colors.grey,
              ),
            ],
          )),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          controller.onInit();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(APPResponsive.width(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome & Date
              Text(
                "Welcome Back!",
                style: TextStyle(
                  fontSize: APPResponsive.fs(6, min: 20, max: 24),
                  fontWeight: FontWeight.bold,
                  color: AppColor.backgroundBlue,
                ),
              ),
              SizedBox(height: APPResponsive.height(0.5)),
              Text(
                "Here is your daily summary",
                style: TextStyle(
                  fontSize: APPResponsive.fs(4, min: 14, max: 16),
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: APPResponsive.height(3)),

              // Stats Cards
              Row(
                children: [
                  Expanded(child: _buildStatCard(
                    title: "Today's Earnings",
                    value: "Rs. 0", // Replace with controller.todayEarnings.value when implemented
                    icon: Icons.account_balance_wallet,
                    color: Colors.green,
                  )),
                  SizedBox(width: APPResponsive.width(4)),
                  Expanded(child: _buildStatCard(
                    title: "Deliveries",
                    value: "0", // Replace with controller.totalDeliveries.value
                    icon: Icons.local_shipping,
                    color: AppColor.backgroundYellow,
                  )),
                ],
              ),

              SizedBox(height: APPResponsive.height(4)),

              // Status Banner
              Obx(() => Container(
                width: double.infinity,
                padding: EdgeInsets.all(APPResponsive.width(4)),
                decoration: BoxDecoration(
                  color: controller.isOnline.value 
                      ? Colors.green.withOpacity(0.1) 
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: controller.isOnline.value ? Colors.green : Colors.red,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      controller.isOnline.value ? Icons.wifi : Icons.wifi_off,
                      color: controller.isOnline.value ? Colors.green : Colors.red,
                    ),
                    SizedBox(width: APPResponsive.width(3)),
                    Expanded(
                      child: Text(
                        controller.isOnline.value 
                            ? "You are online and waiting for orders." 
                            : "You are offline. Go online to receive orders.",
                        style: TextStyle(
                          color: controller.isOnline.value ? Colors.green.shade800 : Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )),

              SizedBox(height: APPResponsive.height(4)),

              // Active Orders Placeholder
              Text(
                "Active Order",
                style: TextStyle(
                  fontSize: APPResponsive.fs(5, min: 18, max: 20),
                  fontWeight: FontWeight.bold,
                  color: AppColor.backgroundBlue,
                ),
              ),
              SizedBox(height: APPResponsive.height(2)),
              
              // Active Orders List
              Obx(() {
                if (controller.activeOrders.isEmpty) {
                  return Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.electric_moped,
                          size: APPResponsive.width(20),
                          color: Colors.grey.shade300,
                        ),
                        SizedBox(height: APPResponsive.height(2)),
                        Text(
                          "No active orders right now",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: controller.activeOrders.map((order) {
                    return GestureDetector(
                      onTap: () {
                        // Set the active order and navigate to Map Tab
                        Get.find<OrderTrackingController>().setActiveOrder(order['id']);
                        Get.find<NavController>().changeIndex(1);
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: APPResponsive.height(2)),
                        padding: EdgeInsets.all(APPResponsive.width(4)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(APPResponsive.width(3)),
                              decoration: BoxDecoration(
                                color: AppColor.backgroundYellow.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.receipt_long, color: AppColor.backgroundYellow),
                            ),
                            SizedBox(width: APPResponsive.width(4)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order['restaurant_name'] ?? "Restaurant",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: APPResponsive.fs(4.5, min: 16, max: 18),
                                    ),
                                  ),
                                  SizedBox(height: APPResponsive.height(0.5)),
                                  Text(
                                    "Status: ${order['status']}",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: APPResponsive.fs(3.5, min: 12, max: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(APPResponsive.width(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(APPResponsive.width(2)),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: APPResponsive.width(6)),
          ),
          SizedBox(height: APPResponsive.height(2)),
          Text(
            value,
            style: TextStyle(
              fontSize: APPResponsive.fs(6, min: 20, max: 24),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: APPResponsive.height(0.5)),
          Text(
            title,
            style: TextStyle(
              fontSize: APPResponsive.fs(3.5, min: 12, max: 14),
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
