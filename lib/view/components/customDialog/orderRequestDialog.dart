import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';
import '../custombuton/custombutton.dart';

class OrderRequestDialog extends StatelessWidget {
  final Map<String, dynamic> orderData;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const OrderRequestDialog({
    Key? key,
    required this.orderData,
    required this.onAccept,
    required this.onReject,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);
    
    // Safely get data assuming the fields exist or providing fallbacks
    String restaurantName = orderData['restaurant_name'] ?? 'Restaurant';
    String pickupAddress = orderData['pickup_address'] ?? 'Pickup Location';
    String dropoffAddress = orderData['order_address'] ?? 'Dropoff Location';
    double totalAmount = (orderData['total_amount'] as num?)?.toDouble() ?? 0.0;
    String paymentMethod = orderData['payment_method'] ?? 'COD';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(APPResponsive.width(5)),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10.0,
              offset: const Offset(0.0, 10.0),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // To make the card compact
          children: <Widget>[
            // Header Icon
            Container(
              padding: EdgeInsets.all(APPResponsive.width(4)),
              decoration: BoxDecoration(
                color: AppColor.backgroundYellow.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_active,
                color: AppColor.backgroundYellow,
                size: APPResponsive.width(10),
              ),
            ),
            SizedBox(height: APPResponsive.height(2)),
            
            Text(
              "New Order Request!",
              style: TextStyle(
                fontSize: APPResponsive.fs(6, min: 20, max: 24),
                fontWeight: FontWeight.bold,
                color: AppColor.backgroundBlue,
              ),
            ),
            SizedBox(height: APPResponsive.height(2)),
            
            // Order Details
            _buildDetailRow(Icons.store, "Pickup", restaurantName, pickupAddress),
            SizedBox(height: APPResponsive.height(1.5)),
            _buildDetailRow(Icons.location_on, "Drop-off", "Customer", dropoffAddress),
            SizedBox(height: APPResponsive.height(1.5)),
            _buildDetailRow(
              Icons.payments, 
              "Amount", 
              "Rs. ${totalAmount.toStringAsFixed(0)}", 
              "Payment: $paymentMethod"
            ),
            
            SizedBox(height: APPResponsive.height(3)),
            
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red),
                      padding: EdgeInsets.symmetric(vertical: APPResponsive.height(1.5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Reject",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SizedBox(width: APPResponsive.width(3)),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.backgroundYellow,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: APPResponsive.height(1.5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Accept",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String subtitle1, String subtitle2) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColor.backgroundBlue, size: APPResponsive.width(6)),
        SizedBox(width: APPResponsive.width(3)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                  fontSize: APPResponsive.fs(3.5, min: 12, max: 14),
                ),
              ),
              SizedBox(height: 2),
              Text(
                subtitle1,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: APPResponsive.fs(4, min: 14, max: 16),
                ),
              ),
              Text(
                subtitle2,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: APPResponsive.fs(3.5, min: 12, max: 14),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
