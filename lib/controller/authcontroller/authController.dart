import 'dart:io';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../../service/supabseService.dart';
import '../../view/components/customSnackbar/customSnackbar.dart';

class AuthController extends GetxController {
  var email = ''.obs;
  var password = ''.obs;
  var otp = ''.obs;
  var isLoading = false.obs;

  // Auth fields
  final loginEmailCont = TextEditingController();
  final loginPassCont = TextEditingController();
  final signupEmailCont = TextEditingController();
  final signupPassCont = TextEditingController();
  final otpCont = TextEditingController();

  // Profile Details for delivery_boys
  final nameCont = TextEditingController();
  final phoneCont = TextEditingController();
  var vehicleType = 'Bike'.obs; // Dropdown value
  final vehicleColorCont = TextEditingController();
  final vehicleNoPlateCont = TextEditingController();
  final licenseNoCont = TextEditingController();
  final idCardNoCont = TextEditingController();

  // Profile Images
  var profileImage = Rxn<File>();
  var idCardImage = Rxn<File>();
  var licenseFrontImage = Rxn<File>();
  var licenseBackImage = Rxn<File>();
  var vehicleImages = <File>[].obs;

  // Location
  var latitude = Rxn<double>();
  var longitude = Rxn<double>();

  final supabase = SupabaseService.client;

  // =========================
  // IMAGE PICKERS
  // =========================
  Future<void> pickImage(Rxn<File> target) async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      target.value = File(pickedFile.path);
    }
  }

  Future<void> pickVehicleImages() async {
    final pickedFiles = await ImagePicker().pickMultiImage();
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      for (var file in pickedFiles) {
        vehicleImages.add(File(file.path));
      }
    }
  }

  void removeVehicleImage(int index) {
    vehicleImages.removeAt(index);
  }

  // =========================
  // LOCATION
  // =========================
  Future<void> fetchLocation() async {
    try {
      isLoading.value = true;
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw "Location services are disabled.";
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw "Location permissions are denied.";
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw "Location permissions are permanently denied.";
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      latitude.value = position.latitude;
      longitude.value = position.longitude;
      CustomSnackbar.showSuccess(title: "Location Fetched", message: "Latitude: ${position.latitude}, Longitude: ${position.longitude}");
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // VALIDATION
  // =========================
  String? validateLogin() {
    if (loginEmailCont.text.trim().isEmpty) return "Email required";
    if (!loginEmailCont.text.contains("@")) return "Valid email enter karo";
    if (loginPassCont.text.trim().isEmpty) return "Password required";
    if (loginPassCont.text.trim().length < 6) return "Password must be 6+ characters";
    return null;
  }

  String? validateSignup(String name) {
    if (name.trim().isEmpty) return "Name required";
    if (signupEmailCont.text.trim().isEmpty) return "Email required";
    if (!signupEmailCont.text.contains("@")) return "Valid email enter karo";
    if (signupPassCont.text.trim().isEmpty) return "Password required";
    if (signupPassCont.text.trim().length < 6) return "Password must be 6+ characters";
    return null;
  }

  // =========================
  // LOGIN
  // =========================
  void login() async {
    final error = validateLogin();
    if (error != null) {
      CustomSnackbar.showWarning(title: "Warning", message: error);
      return;
    }
    try {
      isLoading.value = true;
      final response = await supabase.auth.signInWithPassword(
        email: loginEmailCont.text.trim(),
        password: loginPassCont.text.trim(),
      );

      if (response.user != null) {
        // Check if delivery boy profile exists
        final profile = await supabase
            .from('delivery_boys')
            .select()
            .eq('user_id', response.user!.id)
            .maybeSingle();

        if (profile != null) {
          Get.offAllNamed('/mainNavigation');
        } else {
          CustomSnackbar.showWarning(title: "Incomplete Profile", message: "Please complete your profile.");
          Get.offAllNamed('/profilePage');
        }
      }
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // SIGNUP
  // =========================
  void signupUser(String name) async {
    final error = validateSignup(name);
    if (error != null) {
      CustomSnackbar.showWarning(title: "Warning", message: error);
      return;
    }
    try {
      isLoading.value = true;
      final response = await supabase.auth.signUp(
        email: signupEmailCont.text.trim(),
        password: signupPassCont.text.trim(),
      );
      if (response.user != null) {
        CustomSnackbar.showSuccess(title: "Success", message: "Account created! Please complete your profile.");
        Get.offAllNamed('/profilePage');
      }
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout(BuildContext context) async {
    try {
      await supabase.auth.signOut();
      Get.offAllNamed('/login');
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: e.toString());
    }
  }

  // =========================
  // UPLOAD IMAGE HELPER
  // =========================
  Future<String> uploadImage(File file, String bucket, String path) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      final fullPath = '$path/$fileName';
      await supabase.storage.from(bucket).upload(fullPath, file);
      return supabase.storage.from(bucket).getPublicUrl(fullPath);
    } catch (e) {
      print("Upload error for $path: $e");
      throw "Failed to upload image. Please ensure the bucket '$bucket' is created and public. Error: $e";
    }
  }

  // =========================
  // SAVE PROFILE
  // =========================
  void saveProfile() async {
    try {
      isLoading.value = true;
      final user = supabase.auth.currentUser;
      if (user == null) throw "User not authenticated. Please login again.";

      if (nameCont.text.trim().isEmpty) throw "Full Name is required.";
      if (phoneCont.text.trim().isEmpty) throw "Phone Number is required.";
      if (idCardNoCont.text.trim().isEmpty) throw "ID Card (CNIC) Number is required.";
      if (vehicleColorCont.text.trim().isEmpty) throw "Vehicle Color is required.";
      if (vehicleNoPlateCont.text.trim().isEmpty) throw "Vehicle Number Plate is required.";
      if (licenseNoCont.text.trim().isEmpty) throw "Driving License Number is required.";

      if (profileImage.value == null) throw "Profile Image is required.";
      if (idCardImage.value == null) throw "ID Card Image is required.";
      if (licenseFrontImage.value == null) throw "License Front Image is required.";
      if (licenseBackImage.value == null) throw "License Back Image is required.";
      if (vehicleImages.isEmpty) throw "At least one Vehicle Image is required.";
      
      if (latitude.value == null || longitude.value == null) {
        throw "Please fetch your location by tapping 'Fetch Location'.";
      }

      // Bucket name
      String bucket = 'delivery_documents'; 

      String? profileUrl, idCardUrl, licenseFrontUrl, licenseBackUrl;
      List<String> vehicleUrlList = [];

      if (profileImage.value != null) {
        profileUrl = await uploadImage(profileImage.value!, bucket, '${user.id}/profile');
      }
      if (idCardImage.value != null) {
        idCardUrl = await uploadImage(idCardImage.value!, bucket, '${user.id}/id_card');
      }
      if (licenseFrontImage.value != null) {
        licenseFrontUrl = await uploadImage(licenseFrontImage.value!, bucket, '${user.id}/license_front');
      }
      if (licenseBackImage.value != null) {
        licenseBackUrl = await uploadImage(licenseBackImage.value!, bucket, '${user.id}/license_back');
      }

      for (var file in vehicleImages) {
        String vUrl = await uploadImage(file, bucket, '${user.id}/vehicles');
        vehicleUrlList.add(vUrl);
      }

      await supabase.from('delivery_boys').insert({
        'user_id': user.id,
        'name': nameCont.text.trim(),
        'phone': phoneCont.text.trim(),
        'vehicle_type': vehicleType.value,
        'vehicle_color': vehicleColorCont.text.trim(),
        'vehicle_no_plate': vehicleNoPlateCont.text.trim(),
        'license_no': licenseNoCont.text.trim(),
        'id_card_no': idCardNoCont.text.trim(),
        'latitude': latitude.value,
        'longitude': longitude.value,
        'profile_image': profileUrl,
        'id_card_image': idCardUrl,
        'license_front_image': licenseFrontUrl,
        'license_back_image': licenseBackUrl,
        'vehicle_images': vehicleUrlList, // Pass List directly, Supabase SDK handles Postgres Array conversion
        'is_online': false,
        'is_verified': 'pending',
      });

      CustomSnackbar.showSuccess(title: "Success", message: "Profile saved successfully!");
      Get.offAllNamed('/mainNavigation');
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // FORGOT PASSWORD
  // =========================
  void forgetPassword() async {
    try {
      isLoading.value = true;
      if (loginEmailCont.text.isEmpty) throw "Enter your email to reset password";
      await supabase.auth.resetPasswordForEmail(loginEmailCont.text.trim());
      Get.toNamed('/otp', arguments: loginEmailCont.text.trim());
      CustomSnackbar.showSuccess(title: "Success", message: "Reset email sent");
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // OTP VERIFY
  // =========================
  void verifyOtp() async {
    try {
      isLoading.value = true;
      if (otpCont.text.trim().length != 4) {
        throw "OTP must be 4 digits";
      }

      final response = await supabase.auth.verifyOTP(
        email: loginEmailCont.text.trim(),
        token: otpCont.text.trim(),
        type: OtpType.recovery, // Check if this enum works or use the appropriate string/enum
      );

      if (response.session != null || response.user != null) {
        CustomSnackbar.showSuccess(title: "Success", message: "OTP Verified. You can now reset your password.");
        Get.offAllNamed('/login');
      } else {
        throw "Invalid OTP";
      }
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}