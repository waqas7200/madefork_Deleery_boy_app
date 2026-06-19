import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/authController/authController.dart';
import '../../../components/customTexormFeld/customTexformfeld.dart';
import '../../../components/custombuton/custombutton.dart';
import '../../../utils/appResponsive/appResponsive.dart';
import '../../../utils/appcolors/appcolors.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Complete Profile", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: "Logout",
            onPressed: () => controller.logout(context),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColor.mainGradient,
        ),
        padding: EdgeInsets.symmetric(horizontal: APPResponsive.width(5.5)),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: APPResponsive.height(2)),
                // ================= PROFILE IMAGE =================
                Center(
                  child: Stack(
                    children: [
                      Obx(() {
                        final file = controller.profileImage.value;
                        return CircleAvatar(
                          radius: APPResponsive.width(15),
                          backgroundColor: Colors.white.withOpacity(0.3),
                          child: ClipOval(
                            child: SizedBox(
                              width: APPResponsive.width(30),
                              height: APPResponsive.width(30),
                              child: file != null
                                  ? Image.file(file, fit: BoxFit.cover)
                                  : const Icon(Icons.person, size: 50, color: Colors.white),
                            ),
                          ),
                        );
                      }),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => controller.pickImage(controller.profileImage),
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColor.backgroundYellow,
                            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: APPResponsive.height(4)),

                // ================= FIELDS =================
                CustomTextFeildResturientSide(
                  label: "Full Name",
                  icon: Icons.person,
                  controller: controller.nameCont,
                  hint: "Enter full name",
                  prefixIcon: Icons.person,
                  onChanged: (v) {},
                ),
                SizedBox(height: APPResponsive.height(2)),

                CustomTextFeildResturientSide(
                  label: "Phone Number",
                  icon: Icons.phone,
                  controller: controller.phoneCont,
                  hint: "Enter phone number",
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  onChanged: (v) {},
                ),
                SizedBox(height: APPResponsive.height(2)),

                CustomTextFeildResturientSide(
                  label: "ID Card (CNIC) Number",
                  icon: Icons.badge,
                  controller: controller.idCardNoCont,
                  hint: "Enter CNIC (xxxxx-xxxxxxx-x)",
                  prefixIcon: Icons.badge,
                  keyboardType: TextInputType.phone,
                  onChanged: (v) {},
                ),
                SizedBox(height: APPResponsive.height(2)),

                CustomTextFeildResturientSide(
                  label: "Vehicle Type",
                  icon: Icons.two_wheeler,
                  controller: TextEditingController(text: controller.vehicleType.value),
                  hint: "e.g., Bike, Car",
                  prefixIcon: Icons.two_wheeler,
                  onChanged: (v) => controller.vehicleType.value = v,
                ),
                SizedBox(height: APPResponsive.height(2)),

                CustomTextFeildResturientSide(
                  label: "Vehicle Color",
                  icon: Icons.color_lens,
                  controller: controller.vehicleColorCont,
                  hint: "Enter vehicle color",
                  prefixIcon: Icons.color_lens,
                  onChanged: (v) {},
                ),
                SizedBox(height: APPResponsive.height(2)),

                CustomTextFeildResturientSide(
                  label: "Vehicle Number Plate",
                  icon: Icons.numbers,
                  controller: controller.vehicleNoPlateCont,
                  hint: "Enter vehicle number",
                  prefixIcon: Icons.numbers,
                  onChanged: (v) {},
                ),
                SizedBox(height: APPResponsive.height(2)),

                CustomTextFeildResturientSide(
                  label: "Driving License Number",
                  icon: Icons.credit_card,
                  controller: controller.licenseNoCont,
                  hint: "Enter license number",
                  prefixIcon: Icons.credit_card,
                  onChanged: (v) {},
                ),
                SizedBox(height: APPResponsive.height(4)),

                // ================= IMAGE UPLOADS =================
                _buildImagePickerRow(
                  title: "ID Card Image",
                  imageFile: controller.idCardImage,
                  onTap: () => controller.pickImage(controller.idCardImage),
                ),
                SizedBox(height: APPResponsive.height(2)),

                _buildImagePickerRow(
                  title: "License Front Image",
                  imageFile: controller.licenseFrontImage,
                  onTap: () => controller.pickImage(controller.licenseFrontImage),
                ),
                SizedBox(height: APPResponsive.height(2)),

                _buildImagePickerRow(
                  title: "License Back Image",
                  imageFile: controller.licenseBackImage,
                  onTap: () => controller.pickImage(controller.licenseBackImage),
                ),
                SizedBox(height: APPResponsive.height(4)),

                // ================= MULTIPLE VEHICLE IMAGES =================
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Vehicle Images (Max 4)",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                SizedBox(height: APPResponsive.height(1)),

                Obx(() {
                  return Container(
                    height: APPResponsive.height(15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        // ADD BUTTON
                        GestureDetector(
                          onTap: controller.pickVehicleImages,
                          child: Container(
                            width: APPResponsive.width(20),
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColor.backgroundYellow.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColor.backgroundYellow),
                            ),
                            child: Icon(Icons.add_photo_alternate, color: AppColor.backgroundYellow),
                          ),
                        ),
                        // IMAGES LIST
                        Expanded(
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: controller.vehicleImages.length,
                            itemBuilder: (context, index) {
                              final localFile = controller.vehicleImages[index];
                              return Stack(
                                children: [
                                  Container(
                                    width: APPResponsive.width(20),
                                    margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.white.withOpacity(0.5)),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(localFile, fit: BoxFit.cover),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () => controller.removeVehicleImage(index),
                                      child: const CircleAvatar(
                                        radius: 10,
                                        backgroundColor: Colors.red,
                                        child: Icon(Icons.close, size: 12, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                // ================= LOCATION =================
                SizedBox(height: APPResponsive.height(4)),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Location Coordinates",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                SizedBox(height: APPResponsive.height(1)),
                Obx(() => Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(APPResponsive.width(4)),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          if (controller.latitude.value != null && controller.longitude.value != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                "Lat: ${controller.latitude.value}\nLng: ${controller.longitude.value}",
                                style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            )
                          else
                            const Padding(
                              padding: EdgeInsets.only(bottom: 10),
                              child: Text(
                                "Location not fetched yet",
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ElevatedButton.icon(
                            onPressed: controller.isLoading.value ? null : controller.fetchLocation,
                            icon: const Icon(Icons.my_location),
                            label: const Text("Fetch My Location"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.backgroundYellow,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                SizedBox(height: APPResponsive.height(5)),

                // ================= SUBMIT =================
                Obx(() => CustomButton(
                  text: 'Save Profile',
                  isLoading: controller.isLoading.value,
                  onPressed: controller.saveProfile,
                )),

                SizedBox(height: APPResponsive.height(5)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerRow({
    required String title,
    required Rxn<File> imageFile,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        SizedBox(height: APPResponsive.height(1)),
        Obx(() {
          final hasLocal = imageFile.value != null;
          return GestureDetector(
            onTap: onTap,
            child: Container(
              height: APPResponsive.height(15),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: hasLocal
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(imageFile.value!, width: double.infinity, fit: BoxFit.cover),
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_file, size: 40, color: AppColor.backgroundYellow),
                          SizedBox(height: APPResponsive.height(1)),
                          const Text("Tap to upload", style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
            ),
          );
        }),
      ],
    );
  }
}