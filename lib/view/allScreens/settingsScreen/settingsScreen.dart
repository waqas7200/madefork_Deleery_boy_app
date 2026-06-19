import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../service/supabseService.dart';
import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';
import '../historyScreen/historyScreen.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Settings", style: TextStyle(color: AppColor.backgroundBlue, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(APPResponsive.width(5)),
        children: [
          ListTile(
            leading: Icon(Icons.person, color: AppColor.backgroundBlue),
            title: Text("Edit Profile"),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // Get.toNamed('/editProfile');
            },
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.history, color: AppColor.backgroundBlue),
            title: Text("Delivery History"),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Get.to(() => HistoryScreen());
            },
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: () async {
              await SupabaseService.client.auth.signOut();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
    );
  }
}
