import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controller/historyController/historyController.dart';
import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';

class HistoryScreen extends StatelessWidget {
  HistoryScreen({super.key});

  final HistoryController controller = Get.put(HistoryController());

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          "Delivery History",
          style: TextStyle(color: AppColor.backgroundBlue, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.historyList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: APPResponsive.width(20), color: Colors.grey.shade300),
                SizedBox(height: APPResponsive.height(2)),
                Text(
                  "No deliveries yet",
                  style: TextStyle(color: Colors.grey, fontSize: APPResponsive.fs(4.5, min: 16, max: 18)),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(APPResponsive.width(4)),
          itemCount: controller.historyList.length,
          itemBuilder: (context, index) {
            final order = controller.historyList[index];
            return _buildHistoryCard(order);
          },
        );
      }),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> order) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Order #${order['order_id'].toString().substring(0, 8)}",
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColor.backgroundBlue),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order['status']?.toUpperCase() ?? 'COMPLETED',
                  style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Icon(Icons.store, size: 16, color: Colors.grey),
              SizedBox(width: 5),
              Expanded(child: Text(order['restaurant_name'] ?? 'Restaurant', style: TextStyle(color: Colors.black87))),
            ],
          ),
          SizedBox(height: 5),
          Row(
            children: [
              Icon(Icons.person, size: 16, color: Colors.grey),
              SizedBox(width: 5),
              Expanded(child: Text(order['order_address'] ?? 'Customer Location', style: TextStyle(color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order['order_time'] != null ? order['order_time'].toString().substring(0, 10) : 'Date',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                "Rs. ${order['total_amount'] ?? 0}",
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColor.backgroundYellow, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
