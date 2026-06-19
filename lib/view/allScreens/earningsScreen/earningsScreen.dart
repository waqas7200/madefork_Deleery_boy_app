import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controller/earningsController/earningsController.dart';
import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';

class EarningsScreen extends StatelessWidget {
  EarningsScreen({super.key});

  final EarningsController controller = Get.put(EarningsController());

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          "Earnings",
          style: TextStyle(color: AppColor.backgroundBlue, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(APPResponsive.width(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Total Earnings Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(APPResponsive.width(6)),
                decoration: BoxDecoration(
                  gradient: AppColor.mainGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total Earnings", style: TextStyle(color: Colors.white70, fontSize: APPResponsive.fs(4.5, min: 16, max: 18))),
                    SizedBox(height: APPResponsive.height(1)),
                    Text(
                      "Rs. ${controller.totalEarnings.value}",
                      style: TextStyle(color: Colors.white, fontSize: APPResponsive.fs(8, min: 28, max: 32), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: APPResponsive.height(4)),
              
              // Cash to Collect Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(APPResponsive.width(5)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.red.shade200),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 5)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(Icons.money_off, color: Colors.red),
                    ),
                    SizedBox(width: APPResponsive.width(4)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Cash to Deposit (COD)", style: TextStyle(color: Colors.grey.shade600, fontSize: APPResponsive.fs(4, min: 14, max: 16))),
                          Text("Rs. ${controller.cashToCollect.value}", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: APPResponsive.fs(5, min: 18, max: 20))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: APPResponsive.height(4)),
              Text("Recent Transactions", style: TextStyle(color: AppColor.backgroundBlue, fontWeight: FontWeight.bold, fontSize: APPResponsive.fs(5, min: 18, max: 20))),
              SizedBox(height: APPResponsive.height(2)),
              
              // Placeholder for transactions list
              Center(
                child: Column(
                  children: [
                    SizedBox(height: APPResponsive.height(4)),
                    Icon(Icons.receipt_long, size: 60, color: Colors.grey.shade300),
                    SizedBox(height: APPResponsive.height(2)),
                    Text("No transactions yet", style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            ],
          ),
        );
      }),
    );
  }
}
