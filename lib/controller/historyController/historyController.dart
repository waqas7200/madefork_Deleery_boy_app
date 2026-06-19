import 'package:get/get.dart';
import '../../service/supabseService.dart';
import '../../view/components/customSnackbar/customSnackbar.dart';

class HistoryController extends GetxController {
  final supabase = SupabaseService.client;
  var isLoading = false.obs;
  var historyList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _fetchHistory();
  }

  void _fetchHistory() async {
    try {
      isLoading.value = true;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // Get delivery boy ID
      final profile = await supabase.from('delivery_boys').select('id').eq('user_id', user.id).maybeSingle();
      if (profile == null) return;

      final boyId = profile['id'];

      // Fetch completed orders
      final response = await supabase
          .from('delivery_orders')
          .select()
          .eq('delivery_boy_id', boyId)
          .eq('status', 'delivered')
          .order('order_time', ascending: false);

      historyList.value = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      CustomSnackbar.showError(title: "Error", message: "Failed to load history: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
