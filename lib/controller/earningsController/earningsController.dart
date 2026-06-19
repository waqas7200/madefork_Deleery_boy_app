import 'package:get/get.dart';
import '../../service/supabseService.dart';
import '../../view/components/customSnackbar/customSnackbar.dart';

class EarningsController extends GetxController {
  final supabase = SupabaseService.client;
  var isLoading = false.obs;
  
  var totalEarnings = 0.0.obs;
  var cashToCollect = 0.0.obs; // COD amount to be given to admin

  @override
  void onInit() {
    super.onInit();
    _fetchEarnings();
  }

  void _fetchEarnings() async {
    try {
      isLoading.value = true;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase.from('delivery_boys').select('id').eq('user_id', user.id).maybeSingle();
      if (profile == null) return;

      final boyId = profile['id'];

      // Fetch all delivered orders
      final response = await supabase
          .from('delivery_orders')
          .select()
          .eq('delivery_boy_id', boyId)
          .eq('status', 'delivered');

      double earnings = 0.0;
      double cod = 0.0;

      for (var order in response) {
        // Assume delivery fee is 10% of total_amount or a fixed fee
        // We use a dummy fixed fee of Rs. 100 per delivery for demonstration
        earnings += 100.0; 
        
        if (order['payment_method'] == 'COD') {
          cod += (order['total_amount'] as num?)?.toDouble() ?? 0.0;
        }
      }

      totalEarnings.value = earnings;
      cashToCollect.value = cod;

    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: "Failed to load earnings: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
